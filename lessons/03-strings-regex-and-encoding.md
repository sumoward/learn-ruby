# 3. Strings, regexes, and UTF-8

**Read:** [`parser.rb`](../lib/book_bargain_hunter/parser.rb) and [`parser_spec.rb`](../spec/parser_spec.rb).

```ruby
cleaned = value.to_s.gsub(/[€£$]|EUR|GBP/i, "").strip
return nil if cleaned.start_with?("-")

cleaned = cleaned.delete_prefix("+").strip
return nil if cleaned.start_with?("+", "-")
```

```ruby
return nil unless cleaned.match?(/\A\d+(?:\.\d+)?\z/)

amount = Float(cleaned)
```

**Takeaways:** `gsub` removes all matches, including currency codes matched
case-insensitively with `/i`. `strip` removes surrounding whitespace; one
leading plus sign is removed before examining separators.
`tr(",", ".")` replaces individual characters. With both separators present, the
rightmost is treated as the decimal marker. `\A` and `\z` anchor the whole string
so unrelated text can't pass just because it contains a digit. The parser
and CSV writer specify UTF-8 so euro symbols and accents don't depend on
the terminal's default encoding. Removing a currency marker does **not**
convert that currency to euros.

**Try it:**

1. In `irb -Ilib -rbook_bargain_hunter`, call
   `BookBargainHunter::Parser.money` with `"€1,200.50"`, `"€1.200,50"`,
   and `"EUR -4,50"`. Predict the result each time.
2. Compare `money("price 4.50")` with `money("4.50")` on the same module.
   Which would pass a regex that searched for a number anywhere?
