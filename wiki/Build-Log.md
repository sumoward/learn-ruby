# Build log — learn-ruby (Day 5, 2026-12-21)

- Checked the live repo first: scaffold-only at head `cea33b1`
  (ACCESSIBILITY.md already added by the community-standards fill), no
  sample app yet, so no duplicate-push risk.
- No Ruby on the build box (`ruby`/`gem`/`bundle` all missing) — fetched a portable Ruby 3.3.6
  (apt was crawling) before running tests, so specs could actually run.
- Built the book bargain hunter as a gem: `Listing` (`Data.define`),
  `Hunter` (full-length/English-or-Latin/under-cap rules, value ranking,
  rejection reasons), `Parser` (stdlib CSV/JSON, lazy Nokogiri HTML),
  `CLI` (OptionParser, table, `--explain`, `--csv` export), `exe/`
  executable, gemspec/Gemfile/Rakefile.
- Example listings deliberately include the traps: a Little Black
  Classic, a selection, an abridged edition, a pocket guide, a French
  edition, an over-cap *Ulysses*, and a broken row with no price.
- RSpec suite: 22 examples, 0 failures. It covers the rules table-driven, parsers for all three
  formats, money normalisation, end-to-end ranking, and the CLI
  (table + explain + CSV export).
- Community standards were already complete in the scaffold
  (README replaced with the real one; LICENSE/CONTRIBUTING/SECURITY/
  ACCESSIBILITY/CODE_OF_CONDUCT/templates untouched). CI staged at
  `docs/github-actions-ci.yml` because the GitHub App cannot write
  `.github/workflows/`. Wiki sources in `wiki/` pending wiki-UI publish;
  About/topics not exposed by the connector.
- Next: Day 6 learn-raku — grammar-based log parser.
