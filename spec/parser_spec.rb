# frozen_string_literal: true

require_relative "spec_helper"

RSpec.describe BookBargainHunter::Parser do
  let(:examples) { File.expand_path("../examples", __dir__) }

  it "parses the example CSV, skipping the broken row" do
    listings = described_class.parse_file(File.join(examples, "listings.csv"))
    expect(listings.size).to eq(12)
    middlemarch = listings.find { |l| l.title == "Middlemarch" }
    expect(middlemarch.price_eur).to eq(4.50)
    expect(middlemarch.pages).to eq(880)
  end

  it "parses JSON, including a comma-decimal euro price" do
    listings = described_class.parse_file(File.join(examples, "listings.json"))
    expect(listings.map(&:title)).to include("The Brothers Karamazov", "De Bello Gallico")
    expect(listings.last.price_eur).to eq(4.20)
    expect(listings.last.language).to eq("la")
  end

  it "parses saved HTML with Nokogiri CSS selectors" do
    listings = described_class.parse_file(File.join(examples, "listings.html"))
    expect(listings.map(&:title)).to eq(["Jane Eyre", "The Waste Land (Mini)"])
    expect(listings.first.pages).to eq(532)
    expect(listings.first.url).to end_with("jane-eyre")
  end

  it "normalises money strings" do
    expect(described_class.money("€4.50")).to eq(4.50)
    expect(described_class.money("EUR 4,50")).to eq(4.50)
    expect(described_class.money(3)).to eq(3.0)
    expect(described_class.money("free!")).to be_nil
    expect(described_class.money(nil)).to be_nil
  end

  it "end to end: the example CSV yields exactly the true bargains, ranked" do
    listings = described_class.parse_file(File.join(examples, "listings.csv"))
    titles = BookBargainHunter::Hunter.new.hunt(listings).map { |r| r.listing.title }
    expect(titles).to contain_exactly(
      "Middlemarch", "The Aeneid", "Crime and Punishment",
      "Meditations", "The Iliad", "The Odyssey"
    )
    expect(titles.first).to eq("Middlemarch") # 880pp at €4.50 = 196 pages/€ + 65% off RRP
  end
end

RSpec.describe BookBargainHunter::CLI do
  require "stringio"
  require "tmpdir"

  it "prints a ranked table, explains rejections, and exports CSV" do
    out = StringIO.new
    Dir.mktmpdir do |dir|
      csv_path = File.join(dir, "out.csv")
      code = described_class.new(
        ["--explain", "--csv", csv_path, File.expand_path("../examples/listings.csv", __dir__)],
        out: out, err: StringIO.new
      ).run
      expect(code).to eq(0)
      expect(out.string).to match(/Meditations/)
      expect(out.string).to match(/Rejected \(\d+\)/)
      expect(File.read(csv_path, encoding: 'UTF-8')).to match(/rank,title/)
      expect(File.read(csv_path, encoding: 'UTF-8')).to match(/Meditations/)
    end
  end

  it "returns 2 with no input files" do
    expect(described_class.new([], out: StringIO.new, err: StringIO.new).run).to eq(2)
  end
end
