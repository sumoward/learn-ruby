# 5. CSV, JSON, and command-line options

**Read:** [`cli.rb`](../lib/book_bargain_hunter/cli.rb) and [`parser.rb`](../lib/book_bargain_hunter/parser.rb).

```ruby
opts.on("--min-pages N", OptionParser::DecimalInteger, "minimum pages (default #{Hunter::MIN_PAGES})") do |v|
  @options[:min_pages] = v
end
```

```ruby
def sanitize_csv_cell(value)
  value.is_a?(String) && value.start_with?("=", "+", "-", "@", "\t", "\r") ? "'#{value}" : value
end
```

**Takeaways:** `OptionParser` runs each option's block and converts its value
to the requested type. `DecimalInteger` reads `0100` as 100, not octal.
The CLI returns `0` on success (including help and
version), `2` for option or usage errors, and `1` for file or parser errors.
`CSV.parse` uses a header-conversion block; `JSON.parse` can return symbol
keys, but the program still needs to check the structure. CSV quoting alone
does not stop spreadsheets from interpreting text as a formula. The export
prefixes risky strings with an apostrophe and leaves numeric cells alone.

**Try it:**

1. Run `exe/book-bargain-hunter --help` and then `echo $?` in Bash. Repeat
   with `--limit 0` and with a filename that doesn't exist. Which exit code
   matches each case?
2. Make a CSV with header `title,price,pages` and row `=1+1,3,120`. Export
   it with `--csv` to a different file and inspect the title in a text
   editor. Check that the title is prefixed and the price isn't.
