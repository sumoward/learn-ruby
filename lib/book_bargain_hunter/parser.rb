# frozen_string_literal: true

require "csv"
require "json"

module BookBargainHunter
  # Parses saved listings from CSV, JSON, or a saved HTML page.
  #
  # CSV and JSON come from Ruby's standard library (csv, json) -- no gems
  # needed. HTML uses Nokogiri, the standard Ruby HTML parser, loaded
  # lazily so CSV/JSON users never pay for (or need) the native gem.
  module Parser
    module_function

    # Dispatch on extension; unknown extensions are sniffed by first byte.
    # case/in pattern matching (Ruby 3.x) reads better than if/elsif chains
    # for this kind of shape-based dispatch.
    def parse_file(path)
      content = File.read(path, encoding: "UTF-8")
      case File.extname(path).downcase
      in ".csv" then parse_csv(content)
      in ".json" then parse_json(content)
      in ".html" | ".htm" then parse_html(content)
      else
        case content.lstrip[0]
        in "[" | "{" then parse_json(content)
        in "<" then parse_html(content)
        else parse_csv(content)
        end
      end
    end

    def parse_csv(content)
      CSV.parse(content, headers: true, header_converters: ->(h) { h.strip.downcase.to_sym },
                         converters: nil)
         .filter_map { |row| build(row.to_h) }
    end

    def parse_json(content)
      data = JSON.parse(content, symbolize_names: true)
      rows = data.is_a?(Array) ? data : data.fetch(:listings, [])
      rows.filter_map { |row| build(row.transform_keys { |k| k.to_s.downcase.to_sym }) }
    end

    # Saved-page format this understands (see examples/listings.html):
    #   <article class="listing" data-language="en" data-format="Paperback">
    #     <h2 class="title">...</h2><p class="author">...</p>
    #     <span class="price">€4.50</span><span class="rrp">€12.99</span>
    #     <span class="pages">320 pages</span><a class="url" href="...">buy</a>
    #   </article>
    # Nokogiri's CSS selectors + blocks turn scraping into a map.
    def parse_html(content)
      require "nokogiri"
      doc = Nokogiri::HTML(content)
      doc.css("article.listing, .listing").filter_map do |node|
        build(
          title: text(node, ".title"),
          author: text(node, ".author"),
          price_eur: money(text(node, ".price")),
          rrp_eur: money(text(node, ".rrp")),
          pages: text(node, ".pages")&.gsub(/\D/, ""),
          language: node["data-language"],
          format: node["data-format"] || text(node, ".format"),
          url: node.at_css("a.url, a")&.[]("href")
        )
      end
    rescue LoadError
      raise Error, "HTML listings need the nokogiri gem: gem install nokogiri (or bundle install)"
    end

    # Normalise one raw row (symbol keys, string values) into a Listing.
    # Rows without a title or a parseable price are skipped, not fatal:
    # saved listing dumps always contain junk rows.
    def build(row)
      title = row[:title]&.to_s&.strip
      price = money(row[:price_eur] || row[:price])
      return nil if title.nil? || title.empty? || price.nil?

      Listing.new(
        title: title,
        author: row[:author],
        price_eur: price,
        pages: row[:pages],
        language: row[:language] || row[:lang],
        format: row[:format] || row[:edition],
        url: row[:url] || row[:link],
        rrp_eur: money(row[:rrp_eur] || row[:rrp])
      )
    rescue ArgumentError, TypeError
      nil
    end

    # "€4.50" / "EUR 4,50" / "4.5" -> 4.5 ; junk -> nil.
    # Regex + gsub chains are where Ruby's text handling earns its keep.
    def money(value)
      return value.to_f if value.is_a?(Numeric)
      return nil if value.nil?

      cleaned = value.to_s.gsub(/[€£$]|EUR|GBP/i, "").strip.tr(",", ".")
      match = cleaned.match(/\d+(?:\.\d+)?/)
      match && Float(match[0])
    end

    def text(node, selector)
      found = node.at_css(selector)&.text&.strip
      found.nil? || found.empty? ? nil : found
    end
  end
end
