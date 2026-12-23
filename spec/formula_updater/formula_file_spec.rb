# frozen_string_literal: true

RSpec.describe FormulaUpdater::FormulaFile do
  subject(:file) { described_class.new(path: Pathname("widget.rb"), source:) }

  let(:release) { FormulaUpdater::Pin.new(name: "widget", version: "2.0.0", sha256: sha(4)) }
  let(:source) { formula("1.0.0", sha(1), resource("alpha", "1.0.0", sha(2)), resource("beta", "1.0.0", sha(3))) }

  it "refuses a formula that does not install a gem" do
    file = described_class.new(path: Pathname("tool.rb"), source: "class Tool < Formula\nend\n")
    expect { file.with(release:, pins: []) }.to raise_error(FormulaUpdater::Error, /no gem url/)
  end

  it "refuses resource blocks with something between them" do
    split = source.sub("\n  resource \"beta\"", "\n  # Why beta.\n  resource \"beta\"")
    file = described_class.new(path: Pathname("widget.rb"), source: split)
    expect { file.with(release:, pins: []) }.to raise_error(FormulaUpdater::Error, /one run of resource blocks/)
  end

  it "refuses a resource block with an extra line" do
    odd = source.sub("  resource \"beta\" do\n", "  resource \"beta\" do\n    version \"1\"\n")
    file = described_class.new(path: Pathname("widget.rb"), source: odd)
    expect { file.with(release:, pins: []) }.to raise_error(FormulaUpdater::Error, /one run of resource blocks/)
  end

  # The formulae in this tap must stay in the layout the updater understands.
  Dir[File.expand_path("../../Formula/*.rb", __dir__)].each do |formula_path|
    formula_source = File.read(formula_path)
    next unless formula_source.include?("rubygems.org/downloads")

    it "can update #{File.basename(formula_path)}" do
      file = described_class.read(Pathname(formula_path))
      pin = FormulaUpdater::Pin.new(name: "alpha", version: "1.0.0", sha256: sha(7))
      expect(file.with(release:, pins: [pin]).source.scan(/^  resource "/).size).to eq(1)
    end
  end
end
