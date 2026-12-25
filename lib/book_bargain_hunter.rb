# frozen_string_literal: true

# Book bargain hunter: parse saved book listings (CSV / JSON / saved HTML),
# keep only complete full-length works in English or Latin under a price
# cap, rank them by value (pages per euro + discount), print a table and
# optionally export CSV.
#
# Day 5 of the learn-repo sample-app series (learn-ruby).
module BookBargainHunter
  Error = Class.new(StandardError)
end

require_relative "book_bargain_hunter/version"
require_relative "book_bargain_hunter/listing"
require_relative "book_bargain_hunter/hunter"
require_relative "book_bargain_hunter/parser"
require_relative "book_bargain_hunter/cli"
