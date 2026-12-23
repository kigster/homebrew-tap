# frozen_string_literal: true

require "open3"
require "rbconfig"

# Only what needs no network: the usage and the arguments.
# bin/update-formula, run as a command.
RSpec.describe FormulaUpdater do
  define_method(:run) do |*arguments|
    Open3.capture3(RbConfig.ruby, File.expand_path("../bin/update-formula", __dir__), *arguments)
  end

  it "prints its usage on --help" do
    out, _, status = run("--help")
    expect(out).to include("Usage: update-formula", "--dry-run")
    expect(status).to be_success
  end

  [[], ["agent-lock"], ["--bogus", "agent-lock", "1.0.0"]].each do |arguments|
    it "fails with its usage for #{arguments.inspect}" do
      _, err, status = run(*arguments)
      expect(err).to include("Usage: update-formula")
      expect(status.exitstatus).to eq(1)
    end
  end

  it "names a formula that does not exist" do
    _, err, status = run("no-such-gem", "1.0.0")
    expect(err).to match(%r{\Aupdate-formula: no formula at .*/no-such-gem\.rb\Z})
    expect(status.exitstatus).to eq(1)
  end
end
