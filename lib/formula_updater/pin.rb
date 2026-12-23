# frozen_string_literal: true

module FormulaUpdater
  # A gem at an exact version, with the checksum RubyGems publishes for it.
  Pin = Data.define(:name, :version, :sha256) do
    # @return [String] where Homebrew downloads the gem from
    def url = "https://rubygems.org/downloads/#{name}-#{version}.gem"

    # @return [String] the block that pins the gem in a formula
    def to_resource
      <<-RUBY
  resource "#{name}" do
    url "#{url}"
    sha256 "#{sha256}"
  end
      RUBY
    end
  end
end
