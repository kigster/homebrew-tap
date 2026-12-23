# frozen_string_literal: true

require "simplecov"
SimpleCov.start do
  enable_coverage :branch
  skip "/spec/"
  minimum_coverage line: 95, branch: 95
end

require "tmpdir"
require_relative "../lib/formula_updater"
require_relative "support/fake_fetcher"
require_relative "support/pages"

RSpec.configure do |config|
  config.include Pages
  config.disable_monkey_patching!
  config.order = :random
end
