# frozen_string_literal: true

RSpec.describe FormulaUpdater::FormulaFile do
  subject(:file) { described_class.new(path: Pathname("widget.rb"), source:) }

  let(:release) { FormulaUpdater::Pin.new(name: "widget", version: "2.0.0", sha256: sha(4)) }
  let(:pin) { FormulaUpdater::Pin.new(name: "alpha", version: "1.0.0", sha256: sha(7)) }
  let(:source) { formula("1.0.0", sha(1), resource("alpha", "1.0.0", sha(2)), resource("beta", "1.0.0", sha(3))) }

  it "refuses a formula that does not install a gem" do
    file = described_class.new(path: Pathname("tool.rb"), source: "class Tool < Formula\nend\n")
    expect { file.with(release:, pins: []) }.to raise_error(FormulaUpdater::Error, /no gem url/)
  end

  # Each of these would otherwise go stale, or disappear, without a word.
  {
    "a comment between two blocks" => ["\n  resource \"beta\"", "\n  # Why beta.\n  resource \"beta\""],
    "a block with an extra line"   => ["  resource \"beta\" do\n", "  resource \"beta\" do\n    version \"1\"\n"],
    "a block that is not a gem"    => ["https://rubygems.org/downloads/beta-1.0.0.gem", "https://example.com/data.tar.gz"],
    "a block inside on_linux"      => ["  def install\n", "  on_linux do\n    resource \"c\" do\n  def install\n"],
  }.each do |layout, (from, to)|
    it "refuses #{layout}" do
      expect(source).to include(from)
      file = described_class.new(path: Pathname("widget.rb"), source: source.sub(from, to))
      expect { file.with(release:, pins: [pin]) }.to raise_error(FormulaUpdater::Error, /one run of resource blocks/)
    end
  end

  it "refuses to empty a formula of its resource blocks" do
    expect { file.with(release:, pins: []) }.to raise_error(FormulaUpdater::Error, /remove the resource blocks/)
  end

  it "updates a formula whose gem needs no other gems" do
    bare = described_class.new(path: Pathname("widget.rb"), source: formula("1.0.0", sha(1)))
    expect(bare.with(release:, pins: []).source).to eq(formula("2.0.0", sha(4)))
  end

  # The formulae in this tap must stay in the layout the updater understands.
  Dir[File.expand_path("../../Formula/*.rb", __dir__)].each do |formula_path|
    formula_source = File.read(formula_path)
    next unless formula_source.include?("rubygems.org/downloads")

    it "can update #{File.basename(formula_path)}" do
      file = described_class.read(Pathname(formula_path))
      expect(file.with(release:, pins: [pin]).source.scan(/^  resource "/).size).to eq(1)
    end
  end
end
