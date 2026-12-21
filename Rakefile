# frozen_string_literal: true

require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

task default: :spec

desc "Run the demo against the example listings"
task :demo do
  sh "ruby -Ilib exe/book-bargain-hunter --explain examples/listings.csv examples/listings.json examples/listings.html"
end
