# Ideas — learn-ruby book bargain hunter

Extension ideas found while building:

1. **Live sources** — fetch listing pages with `Net::HTTP`/`open-uri` and
   per-shop Nokogiri selector profiles (charity-shop and second-hand
   sites first), with polite rate limiting and a saved-page cache so the
   parser stays testable offline.
2. **Watch mode** — keep a YAML watchlist of wanted titles/authors, re-run
   on a schedule, and only report *new* bargains (dedupe by URL/title in a
   small JSON state file). This is the natural bridge to the monthly
   rare-book watch.
3. **Better value model** — weight by edition quality (hardback, notes,
   translation), penalise ex-library/reading copies, and learn a personal
   pages-per-euro threshold from past buys.
4. **Irish-language exception flag** — the English/Latin rule currently
   rejects Irish editions; whether they should be an exception is an open
   question for Brian, so make it a `--allow-language ga` option rather
   than hard-coding either way.
5. **Duplicate detection** — same work from several sellers: group by
   normalised title+author and show only the best copy, with the others
   as alternates.
6. **Price history** — append each run's results to a CSV ledger and flag
   price drops; Ruby's `csv` makes this a dozen lines.
7. **Publish the gem** — `gem build` + RubyGems release, and a
   `book-bargain-hunter` Homebrew-style install note, once the CLI settles.
8. **RuboCop + steep/rbs** — add linting and gradual typing (RBS signatures
   for `Listing`/`Hunter`) to feel Ruby's optional-typing story.
