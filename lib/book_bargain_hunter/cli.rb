# frozen_string_literal: true

require "csv"
require "optparse"

module BookBargainHunter
  # Command-line interface. OptionParser is stdlib; the block form
  # (opts.on(...) { |v| ... }) is Ruby's blocks-as-callbacks idiom.
  class CLI
    def initialize(argv, out: $stdout, err: $stderr)
      @argv = argv.dup
      @out = out
      @err = err
      @options = { max_price: 5.0, min_pages: Hunter::MIN_PAGES, limit: nil, csv: nil, explain: false }
    end

    def run
      files = parse_options
      return 0 if files == :done

      validate_options
      if files.empty?
        @err.puts "usage: book-bargain-hunter [options] LISTINGS.csv|json|html [...]"
        return 2
      end

      listings = files.flat_map { |path| Parser.parse_file(path) }
      hunter = Hunter.new(max_price_eur: @options[:max_price], min_pages: @options[:min_pages])
      results = hunter.hunt(listings, limit: @options[:limit])

      print_table(results)
      print_rejections(hunter.rejections(listings)) if @options[:explain]
      export_csv(results, @options[:csv]) if @options[:csv]
      0
    rescue OptionParser::ParseError => e
      @err.puts "error: #{e.message}"
      2
    rescue Error, SystemCallError => e
      @err.puts "error: #{e.message}"
      1
    end

    private

    def parse_options
      OptionParser.new do |opts|
        opts.banner = "Book bargain hunter -- full-length classics under a price cap"
        opts.on("--max-price EUR", Float, "price cap (default 5.00)") { |v| @options[:max_price] = v }
        opts.on("--min-pages N", OptionParser::DecimalInteger, "minimum pages (default #{Hunter::MIN_PAGES})") do |v|
          @options[:min_pages] = v
        end
        opts.on("--limit N", OptionParser::DecimalInteger, "show only the top N") { |v| @options[:limit] = v }
        opts.on("--csv PATH", "also export ranked bargains to CSV") { |v| @options[:csv] = v }
        opts.on("--explain", "list rejected listings and why") { @options[:explain] = true }
        opts.on("-h", "--help", "show this help") { @out.puts opts; return :done }
        opts.on("-v", "--version", "show the version") { @out.puts "book-bargain-hunter #{VERSION}"; return :done }
      end.parse!(@argv)
    end

    def validate_options
      unless @options[:max_price].finite? && @options[:max_price] >= 0
        raise OptionParser::InvalidArgument, "--max-price must be a non-negative finite number"
      end
      raise OptionParser::InvalidArgument, "--min-pages must be non-negative" if @options[:min_pages].negative?
      if @options[:limit] && @options[:limit] < 1
        raise OptionParser::InvalidArgument, "--limit must be at least 1"
      end
    end

    def print_table(results)
      if results.empty?
        @out.puts "No bargains found. (Full-length, English/Latin, under the cap -- the rules are strict.)"
        return
      end
      @out.puts format("%-4s %-44s %-22s %7s %6s %7s", "#", "Title", "Author", "Price", "Pages", "Score")
      @out.puts "-" * 96
      # each_with_index + destructuring: no manual counter variable.
      results.each_with_index do |result, index|
        listing = result.listing
        @out.puts format("%-4d %-44s %-22s %7s %6s %7.1f",
                         index + 1, truncate(listing.title, 44), truncate(listing.author.to_s, 22),
                         format("€%.2f", listing.price_eur), listing.pages || "-",
                         result.score)
        @out.puts "     #{result.reasons.join(' · ')}"
        @out.puts "     #{listing.url}" if listing.url
      end
      total = results.sum { |r| r.listing.price_eur }
      @out.puts "-" * 96
      @out.puts "#{results.size} bargain(s), total #{format('€%.2f', total)}"
    end

    def print_rejections(rejections)
      return if rejections.empty?

      @out.puts "\nRejected (#{rejections.size}):"
      rejections.each { |r| @out.puts "  - #{r.listing.title}: #{r.reason}" }
    end

    def export_csv(results, path)
      CSV.open(path, "w", encoding: "UTF-8") do |csv|
        csv << %w[rank title author price_eur pages language format url rrp_eur discount pages_per_euro score reasons]
        results.each_with_index do |result, index|
          h = result.to_h
          csv << [index + 1, h[:title], h[:author], h[:price_eur], h[:pages], h[:language],
                  h[:format], h[:url], h[:rrp_eur], h[:discount], h[:pages_per_euro],
                  h[:score], h[:reasons]].map { |value| sanitize_csv_cell(value) }
        end
      end
      @out.puts "Wrote #{results.size} row(s) to #{path}"
    end

    def sanitize_csv_cell(value)
      value.is_a?(String) && value.start_with?("=", "+", "-", "@", "\t", "\r") ? "'#{value}" : value
    end

    def truncate(text, width)
      text.length > width ? "#{text[0, width - 1]}…" : text
    end
  end
end
