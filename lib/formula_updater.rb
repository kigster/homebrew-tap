# frozen_string_literal: true

require_relative "formula_updater/command"
require_relative "formula_updater/error"
require_relative "formula_updater/fetcher"
require_relative "formula_updater/formula_file"
require_relative "formula_updater/lockfile"
require_relative "formula_updater/pin"
require_relative "formula_updater/pinner"
require_relative "formula_updater/ruby_gems"

# Points a gem-backed formula at a release of its gem: the gem's own `url` and
# `sha256`, and the `resource` blocks that pin its runtime dependencies.
#
# @example
#   FormulaUpdater.update(name: "agent-lock", version: "3.0.0", formulae: Pathname("Formula"))
#
# {.update} is the facade; the classes are internal to it.
module FormulaUpdater
  # Gems a formula installs that its gem does not depend on, by formula. Their
  # versions come from the release's `Gemfile.lock` like any other.
  #
  # dot-agent installs rugged itself on first use, which in a keg would be lost
  # on every upgrade, so the formula builds it.
  EXTRA_GEMS = { "dot-agent" => ["rugged"] }.freeze

  # What an update did, for the command to print.
  Result = Data.define(:release, :changes, :changed) do
    alias_method :changed?, :changed
  end

  # Rewrites the formula for a release.
  #
  # @param name [String] the gem, which is also the formula and the repository
  # @param version [String] without the `v`
  # @param formulae [Pathname] the directory that holds the formulae
  # @param dry_run [Boolean] work everything out, but write nothing
  # @param fetcher [#get] what downloads a URL
  # @param extra_gems [Hash{String => Array<String>}] as {EXTRA_GEMS}
  # @return [Result]
  # @raise [Error] when the release, its lockfile or the formula does not add up
  def self.update(name:, version:, formulae:, dry_run: false, fetcher: Fetcher.new, extra_gems: EXTRA_GEMS)
    formula = FormulaFile.read(formulae/"#{name}.rb")
    ruby_gems = RubyGems.new(fetcher)
    release = ruby_gems.pin(name, version)
    lockfile = Lockfile.for_release(name, version, fetcher:)
    roots = ruby_gems.runtime_dependencies(name, version) | extra_gems.fetch(name, [])
    pins = Pinner.new(ruby_gems:, lockfile:).pins(roots)

    updated = formula.with(release:, pins:)
    updated.write unless dry_run
    Result.new(release:, changes: formula.changes_to(pins), changed: updated.source != formula.source)
  end
end
