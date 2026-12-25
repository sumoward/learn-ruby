# frozen_string_literal: true

require_relative "spec_helper"

RSpec.describe BookBargainHunter::Hunter do
  # A factory-ish helper with keyword defaults + **overrides: Ruby's
  # keyword arguments make test data read like a table.
  def listing(**overrides)
    BookBargainHunter::Listing.new(
      **{ title: "Middlemarch", author: "George Eliot", price_eur: 4.50,
          pages: 880, language: "en", format: "Paperback", rrp_eur: 12.99 }.merge(overrides)
    )
  end

  subject(:hunter) { described_class.new(max_price_eur: 5.0) }

  it "accepts a full-length English classic under the cap" do
    expect(hunter.bargain?(listing)).to be(true)
  end

  it "accepts Latin, rejects other languages" do
    expect(hunter.bargain?(listing(language: "la"))).to be(true)
    expect(hunter.rejection_reason(listing(language: "fr"))).to match(/not English\/Latin/)
  end

  it "rejects anything over the cap, accepts exactly at it" do
    expect(hunter.bargain?(listing(price_eur: 5.00))).to be(true)
    expect(hunter.rejection_reason(listing(price_eur: 5.01))).to match(/over €5\.00/)
  end

  # Table-driven spec: each excluded shape from the standing rules.
  {
    "Penguin Little Black Classics" => { title: "Gatsby (Penguin Little Black Classics)" },
    "mini editions" => { format: "Mini edition" },
    "pocket editions" => { title: "A Pocket Guide to Stoicism" },
    "excerpts" => { title: "Ulysses: Excerpts" },
    "abridged editions" => { title: "Don Quixote (Abridged)" },
    "selections" => { title: "Selected Poems" }
  }.each do |label, overrides|
    it "rejects #{label}" do
      expect(hunter.bargain?(listing(**overrides))).to be(false)
    end
  end

  it "rejects pamphlet-length books even with a clean title" do
    expect(hunter.rejection_reason(listing(pages: 64))).to match(/not a full-length/)
  end

  it "ranks by value: more pages per euro and bigger discount wins" do
    cheap_thick = listing(title: "Thick", price_eur: 2.50, pages: 800, rrp_eur: 10.0)
    dear_thin = listing(title: "Thin", price_eur: 4.99, pages: 200, rrp_eur: 5.50)
    results = hunter.hunt([dear_thin, cheap_thick])
    expect(results.map { |r| r.listing.title }).to eq(%w[Thick Thin])
    expect(results.first.score).to be > results.last.score
  end

  it "honours limit and reports rejections with reasons" do
    listings = [listing, listing(title: "Dear", price_eur: 9.99), listing(title: "Also Dear", price_eur: 8.0)]
    expect(hunter.hunt(listings, limit: 1).size).to eq(1)
    expect(hunter.rejections(listings).map(&:reason)).to all(match(/over/))
  end

  it "gives human reasons for a bargain" do
    expect(hunter.reasons(listing(language: "la")).join).to match(/pages\/€.*off RRP.*Latin/m)
  end

  it "rejects non-finite or negative price caps and negative page floors" do
    [-1, Float::NAN, Float::INFINITY].each do |price|
      expect { described_class.new(max_price_eur: price) }
        .to raise_error(ArgumentError, "max_price_eur must be a non-negative finite number")
    end
    expect { described_class.new(min_pages: -1) }.to raise_error(ArgumentError, "min_pages must be non-negative")
    expect(described_class.new(max_price_eur: 0, min_pages: 0).hunt([listing(price_eur: 0)]).size).to eq(1)
  end

  it "normalizes a supplied limit and rejects negative limits" do
    expect(hunter.hunt([listing], limit: "1").size).to eq(1)
    expect(hunter.hunt([listing], limit: 0)).to be_empty
    expect { hunter.hunt([], limit: -1) }.to raise_error(ArgumentError, "limit must be non-negative")
  end

  it "parses zero-padded limits and page floors as decimal" do
    expect(hunter.hunt(Array.new(10) { listing }, limit: "0008").size).to eq(8)
    expect(described_class.new(min_pages: "0100").min_pages).to eq(100)
  end
end

RSpec.describe BookBargainHunter::Listing do
  it "is an immutable value object (Data.define)" do
    a = described_class.new(title: "X", price_eur: 1.0)
    b = described_class.new(title: "X", price_eur: 1.0)
    expect(a).to eq(b)
    expect(a).to be_frozen
    expect(a.with(price_eur: 2.0).price_eur).to eq(2.0)
  end

  it "computes discount and pages per euro, safely with unknowns" do
    known = described_class.new(title: "X", price_eur: 5.0, pages: 500, rrp_eur: 10.0)
    expect(known.discount).to eq(0.5)
    expect(known.pages_per_euro).to eq(100.0)
    unknown = described_class.new(title: "Y", price_eur: 5.0)
    expect(unknown.discount).to eq(0.0)
    expect(unknown.pages_per_euro).to eq(0.0)
  end

  it "validates changes when copying a listing" do
    listing = described_class.new(title: "X", price_eur: 1.0)
    expect { listing.with(price_eur: -1.0) }
      .to raise_error(ArgumentError, "price_eur must be a non-negative finite number")
  end

  it "rejects blank titles after stripping" do
    expect { described_class.new(title: " \t ", price_eur: 0) }.to raise_error(ArgumentError, "title cannot be empty")
  end

  %i[price_eur rrp_eur].each do |field|
    it "rejects negative or non-finite #{field}" do
      [-1, Float::NAN, Float::INFINITY].each do |value|
        attributes = { title: "X", price_eur: 0 }.merge(field => value)
        expect { described_class.new(**attributes) }
          .to raise_error(ArgumentError, "#{field} must be a non-negative finite number")
      end
    end
  end

  it "rejects non-positive page counts but accepts zero prices and unknown pages" do
    [0, -1].each do |pages|
      expect { described_class.new(title: "X", price_eur: 0, pages: pages) }
        .to raise_error(ArgumentError, "pages must be positive")
    end

    free = described_class.new(title: " X ", price_eur: 0, rrp_eur: 0)
    expect([free.title, free.price_eur, free.rrp_eur, free.pages]).to eq(["X", 0.0, 0.0, nil])
  end

  it "parses zero-padded page counts as decimal" do
    expect(described_class.new(title: "X", price_eur: 1.0, pages: "0100").pages).to eq(100)
  end
end
