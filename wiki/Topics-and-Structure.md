# Topics and Structure

Follow one of the books in the
[CSV fixture](https://github.com/sumoward/learn-ruby/blob/master/examples/listings.csv):

| Step | Ruby feature |
| --- | --- |
| The [executable](https://github.com/sumoward/learn-ruby/blob/master/exe/book-bargain-hunter) passes `ARGV` to the [CLI](https://github.com/sumoward/learn-ruby/blob/master/lib/book_bargain_hunter/cli.rb). | `OptionParser` blocks, IO, and process exit status. |
| The [parser](https://github.com/sumoward/learn-ruby/blob/master/lib/book_bargain_hunter/parser.rb) picks a format and normalizes each row. | `case/in`, `module_function`, regexes, and lazy `require`. |
| The [listing](https://github.com/sumoward/learn-ruby/blob/master/lib/book_bargain_hunter/listing.rb) validates normalized fields. | `Data.define`, keyword arguments, and guard clauses. |
| The [hunter](https://github.com/sumoward/learn-ruby/blob/master/lib/book_bargain_hunter/hunter.rb) filters books and ranks the survivors. | `Enumerable` blocks, value scoring, and deterministic tie-breaks. |
| The CLI prints results and optionally writes CSV. | Formatting, block-based file handling, and safe text-cell export. |

The [hunter specs](https://github.com/sumoward/learn-ruby/blob/master/spec/hunter_spec.rb)
show the ranking rules in action. The [parser specs](https://github.com/sumoward/learn-ruby/blob/master/spec/parser_spec.rb)
show where malformed input is rejected and where individual rows are skipped.

Next: [Learning Notes](Learning-Notes).
