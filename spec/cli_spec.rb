# frozen_string_literal: true

require "stringio"
require "tmpdir"
require_relative "spec_helper"

RSpec.describe BookBargainHunter::CLI do
  let(:out) { StringIO.new }
  let(:err) { StringIO.new }
  let(:example) { File.expand_path("../examples/listings.csv", __dir__) }

  def run_cli(*args)
    described_class.new(args, out: out, err: err).run
  end

  %w[-h --help].each do |flag|
    it "prints help and exits successfully with #{flag}" do
      expect(run_cli(flag)).to eq(0)
      expect(out.string).to include("--min-pages N", "--version")
      expect(err.string).to be_empty
    end
  end

  %w[-v --version].each do |flag|
    it "prints the version and exits successfully with #{flag}" do
      expect(run_cli(flag)).to eq(0)
      expect(out.string).to eq("book-bargain-hunter #{BookBargainHunter::VERSION}\n")
      expect(err.string).to be_empty
    end
  end

  [
    ["--limit"],
    ["--max-price", "-1"],
    ["--max-price", "1e999"],
    ["--min-pages", "-1"],
    ["--limit", "0"],
    ["--limit", "nonnumeric"],
    ["--unknown-option"]
  ].each do |args|
    it "reports a usage error for #{args.join(' ')}" do
      expect(run_cli(*args)).to eq(2)
      expect(err.string).to start_with("error:").and include(args.first)
      expect(out.string).to be_empty
    end
  end

  it "does not mutate the caller's argument array" do
    args = ["--limit", "1", example].freeze
    expect(described_class.new(args, out: out, err: err).run).to eq(0)
    expect(out.string).to include("1 bargain(s)")
  end

  it "returns 1 for a missing file" do
    Dir.mktmpdir do |dir|
      expect(run_cli(File.join(dir, "missing.csv"))).to eq(1)
      expect(err.string).to start_with("error:").and include("missing.csv")
    end
  end

  it "returns 1 for malformed JSON" do
    Dir.mktmpdir do |dir|
      path = File.join(dir, "broken.json")
      File.write(path, "{")
      expect(run_cli(path)).to eq(1)
      expect(err.string).to start_with("error: invalid JSON:")
    end
  end

  it "returns 1 when the export path is a directory" do
    Dir.mktmpdir do |dir|
      expect(run_cli("--csv", dir, example)).to eq(1)
      expect(err.string).to start_with("error:").and include(dir)
    end
  end

  it "uses the requested minimum page count" do
    expect(run_cli("--min-pages", "800", example)).to eq(0)
    expect(out.string).to include("Middlemarch", "1 bargain(s)")
    expect(out.string).not_to include("The Iliad")
  end

  it "reports when the minimum page count filters out all bargains" do
    expect(run_cli("--min-pages", "1000", example)).to eq(0)
    expect(out.string).to start_with("No bargains found.")
  end

  { "0100" => 1, "0080" => 2 }.each do |min_pages, expected_count|
    it "treats --min-pages #{min_pages} as a decimal page count" do
      Dir.mktmpdir do |dir|
        input = File.join(dir, "listings.csv")
        File.write(input, "title,price,pages\nA Novel,3,100\nAnother Novel,3,80\nShort Novel,3,79\n")

        expect(run_cli("--min-pages", min_pages, input)).to eq(0)
        expect(out.string).to include("#{expected_count} bargain(s)")
      end
    end
  end

  it "treats --limit 0008 as a decimal limit" do
    expect(run_cli("--limit", "0008", example)).to eq(0)
    expect(out.string).to include("6 bargain(s)")
  end

  it "neutralizes formula prefixes in exported text cells" do
    Dir.mktmpdir do |dir|
      input = File.join(dir, "listings.csv")
      output = File.join(dir, "bargains.csv")
      CSV.open(input, "w") do |csv|
        csv << %w[title author format url price pages]
        csv << ["=CMD()", "+Author", "-Format", "@url", 4.5, 100]
      end

      expect(run_cli("--csv", output, input)).to eq(0)
      row = CSV.read(output, headers: true, converters: :numeric).first
      expect(row.values_at("title", "author", "format", "url", "price_eur", "pages"))
        .to eq(["'=CMD()", "'+Author", "'-Format", "'@url", 4.5, 100])
    end
  end
end
