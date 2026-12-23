# frozen_string_literal: true

require "json"

module FormulaUpdater
  # What RubyGems says about a released gem. Reading the checksum here, rather
  # than hashing a download, gives the value `gem install` itself verifies.
  class RubyGems
    # @param fetcher [#get]
    def initialize(fetcher)
      @fetcher = fetcher
      @releases = {}
    end

    # @param name [String]
    # @param version [String]
    # @return [Pin]
    # @raise [Error] when the version is yanked or has no checksum
    def pin(name, version)
      release = release(name, version)
      raise Error, "#{name} #{version} is yanked" if release["yanked"]

      sha256 = release["sha"].to_s
      raise Error, "RubyGems has no checksum for #{name} #{version}" unless sha256.match?(/\A\h{64}\z/)

      Pin.new(name:, version:, sha256:)
    end

    # @param name [String]
    # @param version [String]
    # @return [Array<String>] the names of the gems it needs at run time
    def runtime_dependencies(name, version)
      release(name, version).fetch("dependencies").fetch("runtime").map { |dependency| dependency.fetch("name") }
    end

    private

    # @return [#get]
    attr_reader :fetcher

    # The pure-Ruby platform: Homebrew builds native extensions itself.
    #
    # @return [Hash{String => Object}]
    def release(name, version)
      @releases[[name, version]] ||= JSON.parse(
        fetcher.get("https://rubygems.org/api/v2/rubygems/#{name}/versions/#{version}.json?platform=ruby"),
      )
    end
  end
end
