# learn-ruby

Day 5 of 63 in the learn-repo sample-app series (Day 1 = 2026-12-17
learn-rust, Day 63 = 2027-02-17 egg-timer-wear).

**Sample app:** Book bargain hunter — a CLI gem that parses saved book
listings (CSV / JSON / saved HTML), keeps only complete full-length works
in English or Latin under a price cap (default €5; no Little Black
Classics, mini/pocket selections, excerpts or abridged editions), ranks
them by pages-per-euro plus discount, prints a table with reasons, can
explain every rejection, and exports CSV.

- Run: `bundle install && bundle exec ruby -Ilib exe/book-bargain-hunter --explain examples/listings.csv`
- Tests: `bundle exec rspec`
- Pages: [Ideas](Ideas), [AI-Lessons-Learned](AI-Lessons-Learned),
  [Build-Log](Build-Log)
