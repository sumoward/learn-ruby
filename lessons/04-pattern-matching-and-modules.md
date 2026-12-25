# 4. Pattern matching and modules

**Read:** [`parser.rb`](../lib/book_bargain_hunter/parser.rb).

```ruby
case File.extname(path).downcase
in ".csv" then parse_csv(content)
in ".json" then parse_json(content)
in ".html" | ".htm" then parse_html(content)
else
  case content.lstrip[0]
  in "[" | "{" then parse_json(content)
  in "<" then parse_html(content)
  else parse_csv(content)
  end
end
```

**Takeaways:** Each `in` matches a pattern; `|` allows either literal. The
extension wins when recognized. Otherwise, the fallback examines the
first non-whitespace character. Inside
`module Parser`, `module_function` exposes following methods on
`BookBargainHunter::Parser` without needing an instance. The `require "nokogiri"`
inside `parse_html` loads that library only when called.

**Try it:**

1. Copy `examples/listings.json` to a temporary file without an extension
   and give the CLI that filename. Why does it still use the JSON parser?
2. Give the same copy a `.csv` extension and run it again. Explain which
   branch executes and why sniffing does not override the extension.
