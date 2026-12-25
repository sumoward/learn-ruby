# AI lessons learned — learn-ruby

What the AI got wrong, and what Ruby taught, building the book bargain
hunter on Day 5 (2026-12-21).

## What Ruby taught

- **Enumerable is the language.** The whole filter/rank pipeline is
  `partition` → `map` → `sort_by { [-score, price, title] }` → `first(n)`.
  No index variables, no accumulator flags. Coming from the Rust/Go days,
  the striking thing is how much loop boilerplate simply does not exist.
- **`Data.define` (3.2) is the modern value object.** Frozen instances,
  value equality, `#with` for copy-and-change — Kotlin `data class` /
  Rust struct ergonomics with zero boilerplate and no gem. Older Ruby
  would have meant `Struct` (mutable, positional) or hand-written `==`.
- **Blocks are the callback system.** `OptionParser#on(...) { |v| ... }`,
  `CSV.open(path) { |csv| ... }`, `tap { |r| r << ... }`,
  `filter_map { ... }` — configuration, resource handling, and
  transformation all use the same one mechanism.
- **Stdlib-first is real.** `csv`, `json`, `optparse`, `stringio`,
  `tmpdir` covered parsing, CLI, and test plumbing. The only gem the app
  itself needs is Nokogiri, and only for HTML — so it is loaded lazily
  and CSV/JSON work on a bare Ruby install.
- **Guard clauses + safe navigation** (`author&.strip`, early `return nil`)
  are how Ruby handles messy saved-listing data without nested `if`s or
  exceptions for control flow.
- **Pattern matching (`case/in`)** made format dispatch read as a table.
  It is easy to forget Ruby has it; for shape-based dispatch it beats
  `if/elsif` chains.
- **Keyword arguments** make both construction (`Listing.new(title:,
  price_eur:)`) and RSpec factories (`listing(price_eur: 5.01)`) read
  like documentation, and `**overrides` merging is a one-line factory.

## What the AI got wrong / had to fix

- **Assumed Ruby was installed.** It was not — no `ruby`, `gem`, or
  `bundle` on the build box. Had to fetch a portable Ruby 3.3.6 tarball (apt update
  crawled for minutes) before a single spec could run; "write code, then discover you cannot test it" is the
  recurring Day-1..5 lesson, so check the toolchain first.
- **Hand-computed the expected ranking wrong.** The first spec draft
  claimed *Meditations* (€2.50, 83% off) would rank first; actually
  *Middlemarch* (880pp at €4.50 = 196 pages/€, 65% off) scores higher.
  Pages-per-euro dominates discount by design — the test now says so,
  with the arithmetic in a comment. Never assert a ranking you have not
  computed.
- **`Error` constant defined after the `require_relative`s.** It works
  because `Parser`/`CLI` only reference `BookBargainHunter::Error` at
  runtime, not load time — but it is fragile-looking; defining shared
  constants before requiring the files that use them is cleaner.
- **Rejection-reason order matters.** A 64-page Little Black Classic is
  rejected for page count before the title pattern is checked, so
  `--explain` gives the less informative reason. Reason ordering is a
  UX decision, not an implementation detail.
- **Money parsing is a swamp.** `€4,50` (comma decimal), `EUR 4.50`,
  bare numbers in JSON, empty strings in CSV — each needed handling, and
  `Float()` raising on junk had to be turned into "skip the row", because
  saved listing dumps always contain junk rows.
- **Gemspec executable conventions** (`bindir = "exe"`, `executables`,
  `spec.files` via `Dir[...]`, MFA metadata) are easy to half-remember;
  the gemspec is the packaging contract and deserves the same care as
  the code.
- **Encoding is locale-dependent.** On a US-ASCII locale box, reading back the UTF-8 CSV export raised `ArgumentError: invalid byte sequence in US-ASCII` in specs. Fix: explicit `encoding: "UTF-8"` on both write (`CSV.open`) and read — never rely on `Encoding.default_external`.

## Review pass lessons

- **Test domain boundaries directly.** The sample data didn't exercise negative
  or non-finite prices or non-positive page counts. Constructor specs now
  exercise those boundaries without depending on the parser.
- **CSV quoting is not spreadsheet safety.** The CLI specs inspect the
  exported values: formula-prefixed text gets a leading apostrophe, while
  numeric cells are left alone.
- **Test successful early exits.** `--help` had shared the usage-error path
  and returned `2`. Help and version now return `0`; invalid options still
  return `2`.
- **Build the package, not just the code.** The gem build exposed a missing
  executable bit on the `exe/` entry point even though the specs passed.
- **Check where CI lives.** A YAML sample under `docs/` never runs. The
  workflow now lives under `.github/workflows/` and runs the suite, demo,
  and gem build on the supported Ruby matrix.
- **Check what Bundler can load on every supported Ruby.** Ruby 3.4
  no longer treats `csv` as a default gem. Declare it and load only the
  version constant when Bundler evaluates the gemspec.
