# frozen_string_literal: true

module BookBargainHunter
  # The filtering + ranking rules. These encode Brian's standing cheap-book
  # rules: complete full-length works only -- no Penguin Little Black
  # Classics, no mini/pocket selections, excerpts or abridged editions --
  # and English or Latin only.
  class Hunter
    # Title/format fragments that mark a listing as not a complete work.
    # A frozen constant array + any? with a block is the Ruby way to write
    # what other languages spell as a loop with a flag.
    EXCLUDED_PATTERNS = [
      /little black classic/i,
      /\bmini\b/i,
      /\bpocket\b/i,
      /\bexcerpt/i,
      /\babridged\b/i,
      /\bselected (?:poems|stories|works|essays)\b/i,
      /\bselection\b/i,
      /\bsampler\b/i
    ].freeze

    ALLOWED_LANGUAGES = %w[en eng english la lat latin].freeze

    # Below this, a "book" is a pamphlet/selection whatever the title says.
    MIN_PAGES = 80

    Result = Data.define(:listing, :score, :reasons) do
      def to_h
        listing.to_h.merge(score: score.round(2), reasons: reasons.join("; "))
      end
    end

    Rejection = Data.define(:listing, :reason)

    attr_reader :max_price_eur, :min_pages

    def initialize(max_price_eur: 5.0, min_pages: MIN_PAGES)
      @max_price_eur = Float(max_price_eur)
      @min_pages = min_pages.is_a?(String) ? Integer(min_pages, 10) : Integer(min_pages)
      unless @max_price_eur.finite? && @max_price_eur >= 0
        raise ArgumentError, "max_price_eur must be a non-negative finite number"
      end
      raise ArgumentError, "min_pages must be non-negative" if @min_pages.negative?
    end

    # Why a listing is out, or nil if it is in. Returning the reason (not
    # just true/false) makes the CLI able to explain itself with --explain,
    # and makes specs read as documentation.
    def rejection_reason(listing)
      return "over €#{format('%.2f', max_price_eur)} (#{format('€%.2f', listing.price_eur)})" if listing.price_eur > max_price_eur
      return "language #{listing.language.inspect} is not English/Latin" unless ALLOWED_LANGUAGES.include?(listing.language)
      return "only #{listing.pages} pages -- not a full-length work" if listing.pages && listing.pages < min_pages

      haystack = [listing.title, listing.format].compact.join(" ")
      pattern = EXCLUDED_PATTERNS.find { |p| haystack.match?(p) }
      return "matches excluded pattern #{pattern.inspect} (selection/excerpt/mini edition)" if pattern

      nil
    end

    def bargain?(listing)
      rejection_reason(listing).nil?
    end

    # Value score: pages-per-euro dominates, a real discount adds a bonus,
    # and a known page count beats an unknown one at the same price.
    # sort_by with a negated key is the idiomatic descending sort.
    def score(listing)
      base = listing.pages_per_euro
      base = 20.0 if base.zero? # unknown pages: neutral, not zero
      base + (listing.discount * 100.0)
    end

    def reasons(listing)
      [].tap do |r|
        r << format("€%.2f", listing.price_eur)
        r << "#{listing.pages} pages (#{format('%.0f', listing.pages_per_euro)} pages/€)" if listing.pages
        r << format("%.0f%% off RRP €%.2f", listing.discount * 100, listing.rrp_eur) if listing.discount.positive?
        r << "Latin text" if %w[la lat latin].include?(listing.language)
      end
    end

    # Enumerable is the whole API here: partition, map, sort_by, first.
    # No index variables, no accumulator boilerplate.
    def hunt(listings, limit: nil)
      unless limit.nil?
        limit = limit.is_a?(String) ? Integer(limit, 10) : Integer(limit)
        raise ArgumentError, "limit must be non-negative" if limit.negative?
      end

      kept, = listings.partition { |listing| bargain?(listing) }
      ranked = kept
               .map { |listing| Result.new(listing: listing, score: score(listing), reasons: reasons(listing)) }
               .sort_by { |result| [-result.score, result.listing.price_eur, result.listing.title.downcase] }
      limit ? ranked.first(limit) : ranked
    end

    def rejections(listings)
      listings.filter_map do |listing|
        reason = rejection_reason(listing)
        Rejection.new(listing: listing, reason: reason) if reason
      end
    end
  end
end
