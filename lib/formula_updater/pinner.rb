# frozen_string_literal: true

module FormulaUpdater
  # Pins everything a gem needs at run time: versions from the lockfile,
  # checksums from RubyGems.
  class Pinner
    # How many checksums to ask for at a time.
    WORKERS = 8

    # @param ruby_gems [RubyGems]
    # @param lockfile [Lockfile]
    def initialize(ruby_gems:, lockfile:)
      @ruby_gems = ruby_gems
      @lockfile = lockfile
    end

    # @param roots [Array<String>] the gem's own runtime dependencies
    # @return [Array<Pin>] sorted by name
    # @raise [Error] when a checksum is missing, or is not the locked one
    def pins(roots)
      locked = lockfile.closure(roots).sort_by { |name, _| name.downcase.tr("_", "-") }
      locked.each_slice(WORKERS).flat_map do |batch|
        batch.map { |name, version| Thread.new { quietly { checked_pin(name, version) } } }.map(&:value)
      end
    end

    private

    # @return [RubyGems]
    attr_reader :ruby_gems

    # @return [Lockfile]
    attr_reader :lockfile

    # Lets `Thread#value` raise the error, without also printing it.
    def quietly
      Thread.current.report_on_exception = false
      yield
    end

    # @return [Pin]
    def checked_pin(name, version)
      pin = ruby_gems.pin(name, version)
      locked = lockfile.checksum(name, version)
      raise Error, "#{name} #{version}: Gemfile.lock has no checksum (bundle lock --add-checksums)" if locked.nil?
      return pin if locked == pin.sha256

      raise Error, "#{name} #{version}: RubyGems and Gemfile.lock have different checksums"
    end
  end
end
