# learn-ruby — Book bargain hunter (CLI gem)

Day 5 of a 63-day series of small sample apps, one per language
(Day 1 = 2026-12-17 learn-rust, Day 63 = 2027-02-17 egg-timer-wear).

Ruby's sample is a **book bargain hunter**: point it at saved book listings
(CSV, JSON, or a saved HTML page), and it keeps only the true bargains —
complete, full-length works in English or Latin under a price cap
(default €5) — then ranks them by value and can export CSV.

The filtering rules are my standing cheap-book rules, encoded:

- **Complete full-length works only** — no Penguin Little Black Classics,
  no mini/pocket editions, no selections, excerpts, samplers, or abridged
  editions, and nothing under 80 pages whatever the title claims.
- **English or Latin only.**
- **Under the cap** — exactly at the cap counts.

Ranking is value, not just cheapness: **pages per euro** dominates, with a
bonus for a real discount off RRP. An 880-page *Middlemarch* at €4.50 beats
a thin book at €2.99.

## Why this app for Ruby

Text in, judgement out is Ruby's home turf: blocks and `Enumerable` for the
filter/rank pipeline, regexes for messy money strings (`€4,50`, `EUR 4.50`),
stdlib `csv`/`json`/`optparse` for text formats and options, Nokogiri CSS
selectors for saved HTML, RSpec for readable specs, and a gemspec so the
whole thing packages as a real gem with an executable.

## Run it

Requires Ruby ≥ 3.2 and Bundler for the full project setup. CSV and JSON
use Ruby's bundled libraries; HTML parsing uses Nokogiri and the specs
use RSpec.

```bash
bundle install
bundle exec ruby -Ilib exe/book-bargain-hunter --explain examples/listings.csv
bundle exec ruby -Ilib exe/book-bargain-hunter --max-price 4 --min-pages 100 --limit 3 \
  examples/listings.csv examples/listings.json examples/listings.html
bundle exec ruby -Ilib exe/book-bargain-hunter --csv bargains.csv examples/listings.csv
bundle exec ruby -Ilib exe/book-bargain-hunter --version
bundle exec rspec        # the test suite
bundle exec rake demo    # all three example files, with explanations
```

`--min-pages` sets the minimum for listings with a known page count (default 80).
`--help` lists available options; `--version` prints the gem version.

With the `csv` library available, CSV/JSON also work without Bundler:
`ruby -Ilib exe/book-bargain-hunter examples/listings.csv`.

Input columns (CSV headers / JSON keys): `title, author, price, pages,
language, format, url, rrp`. HTML format is documented in
`lib/book_bargain_hunter/parser.rb` and shown in `examples/listings.html`.
Rows without a title or a parseable price are skipped, not fatal — saved
listing dumps always contain junk.

## Terminal demo (real output)

```text
$ ruby -Ilib exe/book-bargain-hunter --explain examples/listings.csv
#    Title                                        Author                   Price  Pages   Score
------------------------------------------------------------------------------------------------
1    Middlemarch                                  George Eliot             €4.50    880   260.9
     €4.50 · 880 pages (196 pages/€) · 65% off RRP €12.99
...
6 bargain(s), total €25.23

Rejected (6):
  - Ulysses: over €5.00 (€6.50)
  - Selected Poems: matches excluded pattern ...
  - The Great Gatsby (Penguin Little Black Classics): only 64 pages ...
  - Don Quixote (Abridged): matches excluded pattern ...
  - Les Misérables: language "fr" is not English/Latin
  - A Pocket Guide to Stoicism: matches excluded pattern ...
```

Full captured output: [`examples/demo-output.txt`](examples/demo-output.txt).

## Lessons

Start at the top or pick a topic. Each lesson points to the code and has
quick exercises you can run from the repository root.

| Lesson | Practise |
| --- | --- |
| [01 · Values and `Data.define`](lessons/01-values-and-data-define.md) | Build a value object and check what the constructor accepts. |
| [02 · Blocks and `Enumerable`](lessons/02-blocks-and-enumerable.md) | Follow the ranking pipeline and test its tie-breaker. |
| [03 · Strings, regexes, and encoding](lessons/03-strings-regex-and-encoding.md) | Compare valid prices with misleading text. |
| [04 · Pattern matching and modules](lessons/04-pattern-matching-and-modules.md) | See how the parser chooses a format. |
| [05 · CSV, JSON, and `OptionParser`](lessons/05-stdlib-csv-json-optparse.md) | Check exit codes and inspect a safe CSV export. |
| [06 · HTML with Nokogiri](lessons/06-html-parsing-with-nokogiri.md) | Change an HTML fixture and see how missing nodes are handled. |
| [07 · RSpec and table-driven tests](lessons/07-rspec-and-table-driven-tests.md) | Extend an existing spec table and test a boundary. |
| [08 · Gems, Bundler, and Rake](lessons/08-gems-bundler-and-rake.md) | Inspect what the gem packages and what CI runs. |

## Ruby features on show

- **`Data.define`** value objects (`Listing`, `Result`, `Rejection`) —
  frozen, value equality, `#with` copy-and-change, no boilerplate.
- **Blocks + `Enumerable`** everywhere: `partition`, `filter_map`,
  `sort_by { [-score, price, title] }`, `each_with_index`, `sum`, `tap` —
  the pipeline reads as the algorithm, with no index variables.
- **Pattern matching** (`case/in`) for file-format dispatch in the parser.
- **Safe navigation + guard clauses** (`author&.strip`, early `return`)
  instead of nested conditionals for messy real-world data.
- **Keyword arguments** for construction and test factories
  (`listing(price_eur: 5.01)`), and `**overrides` merging in specs.
- **Stdlib-first**: `csv`, `json`, `optparse`. Ruby 3.4 moved `csv` out
  of its default gems, so the gemspec declares it explicitly. Nokogiri is
  also declared but loaded only for HTML.
- **RSpec** with table-driven examples generated from a hash of the
  excluded-edition shapes, `let`, `subject`, and `contain_exactly`.
- **Gem packaging**: `book_bargain_hunter.gemspec`, `exe/` executable,
  `Gemfile` delegating to the gemspec, Rake tasks for spec/demo.

## Layout

```text
lib/book_bargain_hunter.rb          entry point and Error
lib/book_bargain_hunter/version.rb gem version
lib/book_bargain_hunter/listing.rb  Listing value object, discount/value maths
lib/book_bargain_hunter/hunter.rb   filtering rules + ranking + reasons
lib/book_bargain_hunter/parser.rb   CSV / JSON / HTML (Nokogiri) parsers
lib/book_bargain_hunter/cli.rb      OptionParser CLI, table, CSV export
exe/book-bargain-hunter             executable
spec/                               RSpec suite
examples/                           listings.csv / .json / .html + demo output
lessons/                            eight hands-on Ruby lessons
wiki/                               GitHub wiki source pages
.github/workflows/ci.yml           CI workflow (tests, demo, gem build)
```

## Documentation

The [GitHub wiki](https://github.com/sumoward/learn-ruby/wiki) does not yet
have its first page. Until it is initialized, use the checked-in
[wiki pages](wiki/) or jump straight to [AI lessons learned](wiki/AI-Lessons-Learned.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Participation is covered by
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). For security issues, see
[SECURITY.md](SECURITY.md).

## Licence

MIT — see [LICENSE](LICENSE).
