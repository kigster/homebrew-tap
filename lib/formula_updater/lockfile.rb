# frozen_string_literal: true

module FormulaUpdater
  # The gems a release was locked to, from its `Gemfile.lock`.
  class Lockfile
    # Who owns the repositories of the gems in this tap.
    OWNER = "kigster"

    # `    name (1.2.3)` or `    name (1.2.3-arm64-darwin)`
    GEM_LINE = /\A {4}(?<name>\S+) \((?<version>[^)\s-]+)(?:-[^)]+)?\)\z/

    # `      name (~> 1.2)`
    DEPENDENCY_LINE = /\A {6}(?<name>[^\s(]+)/

    # `  name (1.2.3) sha256=…`; a line for one platform only does not match.
    CHECKSUM_LINE = /^  (?<name>\S+) \((?<version>[^)\s-]+)\) sha256=(?<sha256>\h{64})$/

    # A gem in the lockfile, and the gems it depends on.
    Entry = Data.define(:version, :dependencies)

    # @param name [String] the gem, which is also its repository's name
    # @param version [String]
    # @param fetcher [#get]
    # @return [Lockfile]
    # @raise [Error] when the release's tag has no lockfile, or a stale one
    def self.for_release(name, version, fetcher:)
      text = fetcher.get("https://raw.githubusercontent.com/#{OWNER}/#{name}/v#{version}/Gemfile.lock")
      # The gem's own line, under `PATH`. A version bumped without `bundle
      # install` leaves the old one, and dependencies the gem may reject.
      return new(text) if text.match?(/^ {4}#{Regexp.escape(name)} \(#{Regexp.escape(version)}\)$/)

      raise Error, "Gemfile.lock at v#{version} was not locked for #{name} #{version}"
    end

    # @param text [String] the contents of a `Gemfile.lock`
    def initialize(text)
      @entries = {}
      # Only the `GEM` sections: a gem from a path or a git repository has no
      # release Homebrew could download.
      sections = text.scan(/^GEM\n(.*?)(?=^\S|\z)/m).flatten
      current = nil
      sections.join.lines(chomp: true).each do |line|
        if (gem = GEM_LINE.match(line))
          current = @entries[gem[:name]] ||= Entry.new(version: gem[:version], dependencies: [])
        elsif (dependency = DEPENDENCY_LINE.match(line))
          current.dependencies << dependency[:name]
        end
      end
      @checksums = text.scan(CHECKSUM_LINE).to_h { |name, version, sha256| [[name, version], sha256] }
    end

    # The versions of the named gems and of everything they need, in turn.
    #
    # @param roots [Array<String>] gem names
    # @return [Hash{String => String}] versions by gem name
    # @raise [Error] when a gem is not locked to a RubyGems release
    def closure(roots)
      versions = {}
      pending = roots.dup
      while (name = pending.shift)
        # Bundler comes with Ruby and is never locked as a gem.
        next if name == "bundler" || versions.key?(name)

        entry = entries.fetch(name) { raise Error, "Gemfile.lock has no RubyGems version of #{name}" }
        versions[name] = entry.version
        pending.concat(entry.dependencies)
      end
      versions
    end

    # @param name [String]
    # @param version [String]
    # @return [String, nil] the locked checksum, where the lockfile has one
    def checksum(name, version) = checksums[[name, version]]

    private

    # @return [Hash{String => Entry}]
    attr_reader :entries

    # @return [Hash{Array(String, String) => String}]
    attr_reader :checksums
  end
end
