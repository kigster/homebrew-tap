# frozen_string_literal: true

RSpec.describe FormulaUpdater::RubyGems do
  subject(:ruby_gems) { described_class.new(fetcher) }

  let(:fetcher) { FakeFetcher.new(pages) }
  let(:pages) { gem_page("widget", "1.0.0", sha(1), runtime: ["alpha"]) }

  it "asks once for the checksum and the dependencies" do
    expect(ruby_gems.pin("widget", "1.0.0").sha256).to eq(sha(1))
    expect(ruby_gems.runtime_dependencies("widget", "1.0.0")).to eq(["alpha"])
    expect(fetcher.urls.size).to eq(1)
  end

  context "with a yanked version" do
    let(:pages) { gem_page("widget", "1.0.0", sha(1), "yanked" => true) }

    it { expect { ruby_gems.pin("widget", "1.0.0") }.to raise_error(FormulaUpdater::Error, /is yanked/) }
  end

  context "without a checksum" do
    let(:pages) { gem_page("widget", "1.0.0", nil) }

    it { expect { ruby_gems.pin("widget", "1.0.0") }.to raise_error(FormulaUpdater::Error, /no checksum/) }
  end

  it "says that a version it cannot find may be yanked" do
    expect { ruby_gems.pin("widget", "9.0.0") }
      .to raise_error(FormulaUpdater::Error, /widget 9\.0\.0: .*404 \(not released, or yanked\?\)/)
  end

  context "with an answer that is not JSON" do
    let(:pages) { gem_page("widget", "1.0.0", sha(1)).transform_values { "<html>" } }

    it { expect { ruby_gems.pin("widget", "1.0.0") }.to raise_error(FormulaUpdater::Error, /JSON for widget 1\.0\.0/) }
  end

  context "with an answer that lacks the dependencies" do
    let(:pages) { gem_page("widget", "1.0.0", sha(1), "dependencies" => {}) }

    it "names the gem" do
      expect { ruby_gems.runtime_dependencies("widget", "1.0.0") }
        .to raise_error(FormulaUpdater::Error, /dependencies of widget 1\.0\.0/)
    end
  end
end
