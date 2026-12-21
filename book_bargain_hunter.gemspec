# frozen_string_literal: true

require_relative "lib/book_bargain_hunter"

Gem::Specification.new do |spec|
  spec.name = "book_bargain_hunter"
  spec.version = BookBargainHunter::VERSION
  spec.authors = ["Brian Ward"]
  spec.summary = "Hunt full-length classic-book bargains in saved listings (CSV/JSON/HTML)"
  spec.description = "Parses saved book listings, keeps only complete full-length " \
                     "works in English or Latin under a price cap (no Little Black " \
                     "Classics, mini/pocket selections, excerpts or abridged " \
                     "editions), ranks by pages-per-euro plus discount, and " \
                     "exports CSV."
  spec.homepage = "https://github.com/sumoward/learn-ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"
  spec.files = Dir["lib/**/*.rb", "exe/*", "README.md", "LICENSE"]
  spec.bindir = "exe"
  spec.executables = ["book-bargain-hunter"]
  spec.require_paths = ["lib"]

  # Only needed for saved-HTML listings; CSV/JSON are pure stdlib.
  spec.add_dependency "nokogiri", "~> 1.16"

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.13"
  spec.metadata["rubygems_mfa_required"] = "true"
end
