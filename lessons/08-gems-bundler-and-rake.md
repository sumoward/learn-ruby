# 8. Gems, Bundler, Rake, and CI

**Read:** [`book_bargain_hunter.gemspec`](../book_bargain_hunter.gemspec),
[`Rakefile`](../Rakefile), [`ci.yml`](../.github/workflows/ci.yml), and
[`exe/book-bargain-hunter`](../exe/book-bargain-hunter).

The gemspec chooses what to ship and which command to install:

```ruby
spec.files = Dir["lib/**/*.rb", "exe/*", "README.md", "LICENSE"]
spec.bindir = "exe"
spec.executables = ["book-bargain-hunter"]
```

The Rakefile registers RSpec as the default task:

```ruby
RSpec::Core::RakeTask.new(:spec)

task default: :spec
```

**Takeaways:** The executable's shebang selects Ruby, and its file mode
allows direct execution. `bundle install` resolves dependencies declared
by the gemspec; `bundle exec` runs a command with those dependencies.
`bundle exec rake` runs the default spec task, and `bundle exec rake demo`
runs all three fixtures. GitHub Actions repeats the specs, demo, and gem
build on Ruby 3.2, 3.3, and 3.4.

**Try it:**

1. Run `bundle exec rake -T` and `exe/book-bargain-hunter --version`.
   Find where the demo command and reported version are defined.
2. Run `gem build book_bargain_hunter.gemspec`, then
   `gem specification ./book_bargain_hunter-0.1.0.gem executables` (use the
   filename printed by the build if different). Verify the command is included
   and delete the generated artifact.
