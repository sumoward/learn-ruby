# frozen_string_literal: true

require_relative "spec_helper"
require "tmpdir"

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

  it "normalises thousands separators in both separator orders" do
    expect(described_class.money("€1,200.50")).to eq(1200.50)
    expect(described_class.money("€1.200,50")).to eq(1200.50)
    expect(described_class.money("$1,200")).to eq(1200.0)
  end

  it "accepts an explicit plus before the amount" do
    ["+4.50", "€+4.50", "+€4.50"].each do |value|
      expect(described_class.money(value)).to eq(4.5)
    end
    expect(described_class.money("-4.50")).to be_nil
  end

  it "normalises comma-grouped prices with a leading plus" do
    expect(described_class.money("€+1,200")).to eq(1200.0)
    expect(described_class.money("+1,200,000")).to eq(1_200_000.0)
  end

  it "rejects amounts with multiple signs" do
    expect(described_class.money("++4.50")).to be_nil
    expect(described_class.money("+-4.50")).to be_nil
  end

  it "rejects negative and non-finite amounts" do
    ["-€4.50", "EUR -4,50", -1, Float::NAN, Float::INFINITY].each do |value|
      expect(described_class.money(value)).to be_nil
    end
  end

  it "parses CSV rows with blank or padded headers" do
    listings = described_class.parse_csv(" TITLE ,, PRICE \nMiddlemarch,unused,4.50\n")
    expect(listings.map { |listing| [listing.title, listing.price_eur] }).to eq([["Middlemarch", 4.5]])
    expect(described_class.parse_csv("title,price\n")).to be_empty
  end

  it "reports malformed CSV and JSON as domain errors" do
    expect { described_class.parse_csv("title,price\n\"unterminated") }
      .to raise_error(BookBargainHunter::Error, /\Ainvalid CSV:/)
    expect { described_class.parse_json("{") }
      .to raise_error(BookBargainHunter::Error, /\Ainvalid JSON:/)
  end

  it "requires a JSON array or an object with an array of listings" do
    ["null", "12", "{}", '{"listings":{}}', '{"listings":null}'].each do |content|
      expect { described_class.parse_json(content) }
        .to raise_error(BookBargainHunter::Error, "expected JSON array or object with listings")
    end
    expect(described_class.parse_json('{"listings":[]}')).to be_empty
  end

  it "ignores non-object elements in JSON listings" do
    listings = described_class.parse_json('{"listings":[null,3,[],{"Title":"Middlemarch","Price":4.50}]}')
    expect(listings.map(&:title)).to eq(["Middlemarch"])
  end

  it "sniffs CSV, JSON and HTML files without extensions" do
    Dir.mktmpdir do |dir|
      {
        "csv" => "Middlemarch",
        "json" => "The Brothers Karamazov",
        "html" => "Jane Eyre"
      }.each do |extension, title|
        path = File.join(dir, "listings")
        content = File.read(File.join(examples, "listings.#{extension}"), encoding: "UTF-8")
        File.write(path, extension == "csv" ? content : "  \n#{content}")
        expect(described_class.parse_file(path).map(&:title)).to include(title)
      end
    end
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
