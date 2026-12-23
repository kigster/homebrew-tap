# frozen_string_literal: true

require "open3"
require "rbconfig"
require "stringio"

RSpec.describe FormulaUpdater::Command do
  subject(:command) { described_class.new(formulae:, out:, err:, fetcher:) }

  let(:formulae) { Pathname(Dir.mktmpdir) }
  let(:path) { formulae/"widget.rb" }
  let(:out) { StringIO.new }
  let(:err) { StringIO.new }
  let(:before) { formula("1.0.0", sha(1), resource("alpha", "1.0.0", sha(2))) }
  let(:after) { formula("2.0.0", sha(3), resource("alpha", "1.1.0", sha(4))) }
  let(:fetcher) do
    FakeFetcher.new([gem_page("widget", "2.0.0", sha(3), runtime: ["alpha"]), gem_page("alpha", "1.1.0", sha(4)),
                     lockfile_page("widget", "2.0.0", <<~LOCK)].reduce(:merge))
                       PATH
                         specs:
                           widget (2.0.0)

                       GEM
                         specs:
                           alpha (1.1.0)

                       CHECKSUMS
                         alpha (1.1.0) sha256=#{sha(4)}
                     LOCK
  end

  before { path.write(before) }
  after { formulae.rmtree }

  it "updates the formula and reports what changed" do
    expect(command.run(["widget", "2.0.0"])).to eq(0)
    expect(path.read).to eq(after)
    expect(out.string).to eq("widget 2.0.0\n  sha256 #{sha(3)}\n  alpha 1.0.0 -> 1.1.0\n")
  end

  ["-n", "--dry-run"].each do |flag|
    it "writes nothing with #{flag}" do
      expect(command.run([flag, "widget", "2.0.0"])).to eq(0)
      expect(path.read).to eq(before)
      expect(out.string).to include("widget 2.0.0 (dry run, nothing written)\n", "alpha 1.0.0 -> 1.1.0")
    end
  end

  it "takes the version with a v" do
    expect(command.run(["widget", "v2.0.0"])).to eq(0)
    expect(path.read).to eq(after)
  end

  it "fails when there is nothing to change" do
    path.write(after)
    expect(command.run(["widget", "2.0.0"])).to eq(1)
    expect(err.string).to eq("nothing changed; widget is already at 2.0.0\n")
  end

  it "prints its usage on --help" do
    expect(command.run(["--help"])).to eq(0)
    expect(out.string).to include("Usage: update-formula", "--dry-run")
  end

  [[], ["widget"], ["widget", "2.0.0", "more"], ["--bogus", "widget", "2.0.0"]].each do |arguments|
    it "fails with its usage for #{arguments.inspect}" do
      expect(command.run(arguments)).to eq(1)
      expect(err.string).to include("Usage: update-formula")
      expect(path.read).to eq(before)
    end
  end

  ["2.0 0", "2.0.0 ", "", "v", "latest", "../2.0.0"].each do |version|
    it "refuses #{version.inspect} as a version" do
      expect(command.run(["widget", version])).to eq(1)
      expect(err.string).to match(/\Aupdate-formula: ".*" is not a version\n\z/)
      expect(fetcher.urls).to be_empty
    end
  end

  it "prints a problem without a backtrace" do
    expect(command.run(["gadget", "1.0.0"])).to eq(1)
    expect(err.string).to match(%r{\Aupdate-formula: no formula at .*/gadget\.rb\n\z})
  end

  it "runs as bin/update-formula, against this tap's formulae" do
    script = File.expand_path("../../bin/update-formula", __dir__)
    _, problem, status = Open3.capture3(RbConfig.ruby, script, "no-such-gem", "1.0.0")
    expect(problem).to match(%r{\Aupdate-formula: no formula at .*/Formula/no-such-gem\.rb\n\z})
    expect(status.exitstatus).to eq(1)
  end
end
