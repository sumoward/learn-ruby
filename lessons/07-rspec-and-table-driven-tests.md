# 7. RSpec and table-driven tests

**Read:** [`hunter_spec.rb`](../spec/hunter_spec.rb) and [`parser_spec.rb`](../spec/parser_spec.rb).

```ruby
subject(:hunter) { described_class.new(max_price_eur: 5.0) }
```

```ruby
it "rejects pamphlet-length books even with a clean title" do
  expect(hunter.rejection_reason(listing(pages: 64))).to match(/not a full-length/)
end
```

**Takeaways:** `RSpec.describe` groups examples and supplies `described_class`.
`subject(:hunter)` names the object under test; `let(:examples)` in the parser
spec provides a helper value. Both are evaluated lazily and memoized per
example. The `listing(**overrides)` factory merges keyword overrides into
defaults. A hash of edition names and overrides defines a separate `it` for
each row, so one regression won't hide the rest.

**Try it:**

1. Add a `"samplers" => { title: "A History Sampler" }` row to the excluded
   editions table and run `bundle exec rspec spec/hunter_spec.rb`. Predict
   the name of the new example before running with `--format documentation`.
2. Add a page-floor example that compares `listing(pages: 79)` with
   `listing(pages: 80)`. Assert the boundary on both sides, then run the file.
