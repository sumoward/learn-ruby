# frozen_string_literal: true

module BookBargainHunter
  # An immutable value object for one saved book listing.
  #
  # Ruby 3.2's Data.define gives us keyword construction, ==/eql?/hash by
  # value, #with for copy-and-change, and frozen instances for free --
  # the Ruby answer to Kotlin data classes / Rust structs, with no
  # boilerplate and no gem.
  Listing = Data.define(:title, :author, :price_eur, :pages, :language, :format, :url, :rrp_eur) do
    def initialize(title:, author: nil, price_eur:, pages: nil, language: "en",
                   format: nil, url: nil, rrp_eur: nil)
      title = title.to_s.strip
      raise ArgumentError, "title cannot be empty" if title.empty?

      price_eur = Float(price_eur, exception: false)
      unless price_eur&.finite? && price_eur >= 0
        raise ArgumentError, "price_eur must be a non-negative finite number"
      end

      unless pages.nil? || pages.to_s.empty?
        pages = if pages.is_a?(String)
                  Integer(pages, 10, exception: false)
                else
                  Integer(pages, exception: false)
                end
        raise ArgumentError, "pages must be positive" unless pages&.positive?
      else
        pages = nil
      end

      unless rrp_eur.nil? || rrp_eur.to_s.empty?
        rrp_eur = Float(rrp_eur, exception: false)
        unless rrp_eur&.finite? && rrp_eur >= 0
          raise ArgumentError, "rrp_eur must be a non-negative finite number"
        end
      else
        rrp_eur = nil
      end

      super(
        title: title,
        author: author&.to_s&.strip,
        price_eur: price_eur,
        pages: pages,
        language: (language.nil? || language.to_s.empty? ? "en" : language.to_s.strip.downcase),
        format: format&.to_s&.strip,
        url: url&.to_s&.strip,
        rrp_eur: rrp_eur
      )
    end

    def with(**kwargs)
      self.class.new(**deconstruct_keys(nil), **kwargs)
    end

    # Fraction off RRP, 0.0 when unknown. Safe-navigation + a guard clause
    # instead of nested ifs is idiomatic Ruby.
    def discount
      return 0.0 if rrp_eur.nil? || rrp_eur <= 0 || rrp_eur <= price_eur

      (rrp_eur - price_eur) / rrp_eur
    end

    # Pages per euro: the core "value" signal. Unknown page count scores 0
    # rather than raising -- saved listings are messy in real life.
    def pages_per_euro
      return 0.0 if pages.nil? || price_eur <= 0

      pages / price_eur
    end

    def to_h
      super.merge(discount: discount.round(4), pages_per_euro: pages_per_euro.round(2))
    end
  end
end
