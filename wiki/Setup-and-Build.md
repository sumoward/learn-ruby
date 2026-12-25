# Setup and Build

Install Ruby 3.2 or newer and Bundler. From the repository root, run:

```sh
bundle install
bundle exec ruby -Ilib exe/book-bargain-hunter --version
bundle exec ruby -Ilib exe/book-bargain-hunter --explain --min-pages 100 examples/listings.csv
bundle exec rspec
bundle exec rake demo
gem build book_bargain_hunter.gemspec
```

The demo runs the CSV, JSON, and saved-HTML fixtures with rejection
explanations. The HTML path needs Nokogiri, which Bundler installs; the
parser does not fetch pages over the network. The last command builds a
local `.gem`, not a publication. Delete the artifact when you are done.

The [Gemfile](https://github.com/sumoward/learn-ruby/blob/master/Gemfile)
loads dependencies from the
[gemspec](https://github.com/sumoward/learn-ruby/blob/master/book_bargain_hunter.gemspec).
The [CI workflow](https://github.com/sumoward/learn-ruby/blob/master/.github/workflows/ci.yml)
runs the suite, demo, and gem build on Ruby 3.2, 3.3, and 3.4.

Next: [Topics and Structure](Topics-and-Structure).
