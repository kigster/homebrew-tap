# frozen_string_literal: true

require "optparse"

module FormulaUpdater
  # The command line of `bin/update-formula`.
  class Command
    # Stricter than `Gem::Version.correct?`, which takes spaces and nothing at
    # all: the version ends up in URLs.
    VERSION = /\A\d+(\.[0-9A-Za-z]+)*\z/

    # @param formulae [Pathname] the directory that holds the formulae
    # @param out [IO] for the report
    # @param err [IO] for problems
    # @param fetcher [#get] what downloads a URL
    def initialize(formulae:, out: $stdout, err: $stderr, fetcher: Fetcher.new)
      @formulae = formulae
      @out = out
      @err = err
      @fetcher = fetcher
    end

    # @param arguments [Array<String>]
    # @return [Integer] the exit status: 1 when nothing was, or would be, changed
    def run(arguments)
      dry_run = false
      help = false
      parser = OptionParser.new do |options|
        options.banner = "Usage: update-formula [-n] <gem-name> <version>"
        options.on("-n", "--dry-run", "Say what would change, write nothing") { dry_run = true }
        options.on("-h", "--help", "Show this help") { help = true }
      end
      name, version, *extra = parser.parse(arguments)
      if help
        out.puts(parser)
        return 0
      end
      return fail_with(parser) if version.nil? || extra.any?

      version = version.delete_prefix("v")
      return fail_with("update-formula: #{version.inspect} is not a version") unless version.match?(VERSION)

      result = FormulaUpdater.update(name:, version:, formulae:, dry_run:, fetcher:)
      return fail_with("nothing changed; #{name} is already at #{version}") unless result.changed?

      note = " (dry run, nothing written)" if dry_run
      out.puts("#{name} #{version}#{note}", "  sha256 #{result.release.sha256}",
               result.changes.map { |change| "  #{change}" })
      0
    rescue OptionParser::ParseError => e
      fail_with(e.message, parser)
    rescue Error => e
      fail_with("update-formula: #{e.message}")
    end

    private

    # @return [Pathname]
    attr_reader :formulae

    # @return [IO]
    attr_reader :out

    # @return [IO]
    attr_reader :err

    # @return [#get]
    attr_reader :fetcher

    # @return [Integer] the exit status of a failure
    def fail_with(*messages)
      err.puts(messages)
      1
    end
  end
end
