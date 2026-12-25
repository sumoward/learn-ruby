# 2. Blocks and `Enumerable` pipelines

**Read:** [`hunter.rb`](../lib/book_bargain_hunter/hunter.rb) and [`cli.rb`](../lib/book_bargain_hunter/cli.rb).

```ruby
kept, = listings.partition { |listing| bargain?(listing) }
ranked = kept
         .map { |listing| Result.new(listing: listing, score: score(listing), reasons: reasons(listing)) }
         .sort_by { |result| [-result.score, result.listing.price_eur, result.listing.title.downcase] }
```

**Takeaways:**

- `partition` returns two arrays. `kept, =` takes the first and discards the second.
- `sort_by` compares the key arrays left to right. Negating the score gives highest
  score first; ties go to lower prices and then to titles in alphabetical order.
- `filter_map` builds rejection objects and drops `nil` for accepted listings.
  `tap` fills a reasons array while returning that array. In the CLI,
  `results.sum { |r| r.listing.price_eur }` adds only the displayed bargains.

**Try it:**

1. Run `exe/book-bargain-hunter --limit 2 --explain examples/listings.csv`.
   Calculate the first book's score by hand: pages divided by price, plus
   discount as a percentage. Is rejection reporting limited to two entries too?
2. In `irb -Ilib -rbook_bargain_hunter`, create two listings with the same price and page count but different
   titles. Pass them to `BookBargainHunter::Hunter.new.hunt` in reverse
   alphabetical order and check the tie-breaker.
