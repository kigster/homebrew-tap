# frozen_string_literal: true

module FormulaUpdater
  # A formula's source. It changes the gem's `url` and `sha256` and the run of
  # `resource` blocks, and leaves every other line alone.
  class FormulaFile
    # One `resource "name" do … end` for a gem, as {Pin#to_resource} writes it.
    RESOURCE = %r{  resource "[^"]+" do\n    url "https://rubygems\.org/downloads/[^"]+\.gem"\n    sha256 "\h{64}"\n  end\n}

    # Every resource block, with the blank lines between them.
    RESOURCES = /^#{RESOURCE}(?:\n#{RESOURCE})*/

    # The gem's own two lines.
    RELEASE = %r{^  url "https://rubygems\.org/downloads/[^"]+\.gem"\n  sha256 "\h{64}"$}

    # The name and version in a resource block.
    PINNED = %r{resource "(?<name>[^"]+)" do\n    url "https://rubygems\.org/downloads/\k<name>-(?<version>[^"]+)\.gem"}

    # @param path [Pathname]
    # @return [FormulaFile]
    # @raise [Error] when there is no such formula
    def self.read(path)
      raise Error, "no formula at #{path}" unless path.file?

      new(path:, source: path.read)
    end

    # @param path [Pathname]
    # @param source [String]
    def initialize(path:, source:)
      @path = path
      @source = source
    end

    # @return [String]
    attr_reader :source

    # @param release [Pin] the formula's own gem
    # @param pins [Array<Pin>] its dependencies
    # @return [FormulaFile] the changed formula, not yet written
    # @raise [Error] when the formula is not laid out as expected
    def with(release:, pins:)
      raise Error, "#{path}: no gem url and sha256 to update" unless source.match?(RELEASE)

      # A block this class cannot rebuild must stop the update, or it would go
      # stale or disappear: one inside `on_linux`, one that is not a gem, or one
      # set apart by a comment.
      blocks = source.scan(/^\s*resource "/).size
      if pins.empty?
        raise Error, "#{path}: the gem needs no other gems now; remove the resource blocks" if blocks.positive?
      elsif source.scan(RESOURCES).size != 1 || source[RESOURCES].scan(RESOURCE).size != blocks
        raise Error, "#{path}: expected one run of resource blocks, all of them gems"
      end

      updated = source.sub(RELEASE) { %Q(  url "#{release.url}"\n  sha256 "#{release.sha256}") }
      self.class.new(path:, source: updated.sub(RESOURCES) { pins.map(&:to_resource).join("\n") })
    end

    # @param pins [Array<Pin>]
    # @return [Array<String>] one line for each dependency added, moved or removed
    def changes_to(pins)
      before = source.scan(PINNED).to_h
      after = pins.to_h { |pin| [pin.name, pin.version] }
      (before.keys | after.keys).sort.filter_map do |name|
        case [before[name], after[name]]
        in [nil, version] then "added #{name} #{version}"
        in [version, nil] then "removed #{name} #{version}"
        in [old, new] then "#{name} #{old} -> #{new}" if old != new
        end
      end
    end

    # @return [void]
    def write = path.write(source)

    private

    # @return [Pathname]
    attr_reader :path
  end
end
