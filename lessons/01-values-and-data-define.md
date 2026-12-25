# 1. Value objects with `Data.define`

**Read:** [`listing.rb`](../lib/book_bargain_hunter/listing.rb) and [`hunter_spec.rb`](../spec/hunter_spec.rb).

The file starts with `# frozen_string_literal: true`. Inside the `Data.define` block, the constructor checks values before calling `super`:

```ruby
title = title.to_s.strip
raise ArgumentError, "title cannot be empty" if title.empty?

price_eur = Float(price_eur, exception: false)
unless price_eur&.finite? && price_eur >= 0
  raise ArgumentError, "price_eur must be a non-negative finite number"
end
```

**Takeaways:** `Data.define` supplies readers, value equality, frozen instances,
and `#with`, which creates a copy with changed fields. It doesn't deep-freeze
objects stored in those fields. The magic comment freezes string *literals* in
this file, not strings returned by methods such as `strip`. Keywords like
`title:` and `price_eur:` identify what you're passing without relying on order.
The constructor rejects invalid values even if you bypass the parser.

**Try it:** From the repo root, run `irb -Ilib -rbook_bargain_hunter`.

1. Create `book = BookBargainHunter::Listing.new(title: " Middlemarch ", price_eur: "4.50")`.
   Check `book.title`, `book.frozen?`, and `book.with(price_eur: 3).price_eur`.
   Did the original price change?
2. Try the same constructor with `price_eur: Float::NAN`, then with `pages: 0`.
   Compare the errors with the result when you omit `pages` entirely.
