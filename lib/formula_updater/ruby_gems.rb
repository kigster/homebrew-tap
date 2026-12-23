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
    # @raise [Error] when the version is not there, is yanked or has no checksum
    def pin(name, version)
      release = release(name, version)
      # A safeguard: today RubyGems answers 404 for a yanked version.
      raise Error, "#{name} #{version} is yanked" if release["yanked"]

      sha256 = release["sha"].to_s
      raise Error, "RubyGems has no checksum for #{name} #{version}" unless sha256.match?(/\A\h{64}\z/)

      Pin.new(name:, version:, sha256:)
    end

    # @param name [String]
    # @param version [String]
    # @return [Array<String>] the names of the gems it needs at run time
    # @raise [Error] when RubyGems does not list them
    def runtime_dependencies(name, version)
      release(name, version).fetch("dependencies").fetch("runtime").map { |dependency| dependency.fetch("name") }
    rescue KeyError => e
      raise Error, "RubyGems answered without the dependencies of #{name} #{version}: #{e.message}"
    end

    private

    # @return [#get]
    attr_reader :fetcher

    # The source gem, not one built for a platform: Homebrew compiles native
    # extensions itself.
    #
    # @return [Hash{String => Object}]
    # @raise [Error]
    def release(name, version)
      @releases[[name, version]] ||= JSON.parse(
        fetcher.get("https://rubygems.org/api/v2/rubygems/#{name}/versions/#{version}.json?platform=ruby"),
      )
    rescue JSON::ParserError
      raise Error, "RubyGems did not answer with JSON for #{name} #{version}"
    rescue Error => e
      hint = " (not released, or yanked?)" if e.message.end_with?("404")
      raise Error, "#{name} #{version}: #{e.message}#{hint}"
    end
  end
end
