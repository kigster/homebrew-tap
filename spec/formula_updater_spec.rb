# frozen_string_literal: true

RSpec.describe FormulaUpdater do
  subject(:update) { described_class.update(name: "widget", version: "2.0.0", formulae:, dry_run:, fetcher:) }

  let(:formulae) { Pathname(Dir.mktmpdir) }
  let(:path) { formulae/"widget.rb" }
  let(:dry_run) { false }
  let(:fetcher) { FakeFetcher.new(pages) }
  let(:before) do
    formula("1.0.0", sha(1), resource("alpha", "1.0.0", sha(2)), resource("gone", "1.0.0", sha(3)))
  end
  let(:after) do
    formula("2.0.0", sha(4), resource("alpha", "1.1.0", sha(5)), resource("beta", "3.0.0", sha(6)))
  end
  let(:lockfile) do
    <<~LOCK
      PATH
        remote: .
        specs:
          widget (2.0.0)
            alpha (~> 1.0)

      GEM
        remote: https://rubygems.org/
        specs:
          alpha (1.1.0)
            beta
          beta (3.0.0)
          rspec (3.13.2)

      CHECKSUMS
        alpha (1.1.0) sha256=#{sha(5)}
        beta (3.0.0) sha256=#{sha(6)}
    LOCK
  end
  let(:pages) do
    [gem_page("widget", "2.0.0", sha(4), runtime: ["alpha"]), gem_page("alpha", "1.1.0", sha(5)),
     gem_page("beta", "3.0.0", sha(6)), lockfile_page("widget", "2.0.0", lockfile)].reduce(:merge)
  end

  before { path.write(before) }
  after { formulae.rmtree }

  it "moves the gem and rebuilds its pinned dependencies" do
    update
    expect(path.read).to eq(after)
  end

  it "says what changed" do
    expect(update).to have_attributes(
      changed?: true,
      changes:  ["alpha 1.0.0 -> 1.1.0", "added beta 3.0.0", "removed gone 1.0.0"],
      release:  FormulaUpdater::Pin.new(name: "widget", version: "2.0.0", sha256: sha(4)),
    )
  end

  context "with a gem the formula adds" do
    subject(:update) do
      extra_gems = { "widget" => ["extra"] }
      described_class.update(name: "widget", version: "2.0.0", formulae:, fetcher:, extra_gems:)
    end

    let(:lockfile) do
      locked = super().sub("    rspec (3.13.2)\n", "    extra (1.0.0)\n    rspec (3.13.2)\n")
      "#{locked}  extra (1.0.0) sha256=#{sha(7)}\n"
    end
    let(:pages) { super().merge(gem_page("extra", "1.0.0", sha(7))) }

    it "pins it beside the dependencies" do
      update
      expect(path.read).to include(resource("extra", "1.0.0", sha(7)))
    end
  end

  it "leaves development gems out" do
    update
    expect(path.read).not_to include("rspec")
  end

  it "reports no change for a formula that is up to date" do
    path.write(after)
    expect(update).to have_attributes(changed?: false, changes: [])
  end

  it "reports a release whose dependencies stayed the same" do
    path.write(after.sub("widget-2.0.0", "widget-1.0.0"))
    expect(update).to have_attributes(changed?: true, changes: [])
    expect(path.read).to eq(after)
  end

  context "when the lockfile was not updated for the release" do
    let(:lockfile) { super().sub("widget (2.0.0)", "widget (1.9.0)") }

    it { expect { update }.to raise_error(FormulaUpdater::Error, /not locked for widget 2\.0\.0/) }
  end

  context "when the lockfile has no checksum for a gem" do
    let(:lockfile) { super().sub(/^.*beta .*sha256.*\n/, "") }

    it "refuses and leaves the formula alone" do
      expect { update }.to raise_error(FormulaUpdater::Error, /beta 3\.0\.0: Gemfile\.lock has no checksum/)
      expect(path.read).to eq(before)
    end
  end

  context "with a dry run" do
    let(:dry_run) { true }

    it "reports the change and writes nothing" do
      expect(update).to be_changed
      expect(path.read).to eq(before)
    end
  end

  context "when a checksum is not the locked one" do
    let(:pages) { super().merge(gem_page("alpha", "1.1.0", sha(9))) }

    it "refuses and leaves the formula alone" do
      expect { update }.to raise_error(FormulaUpdater::Error, /alpha 1\.1\.0: .*different checksums/)
      expect(path.read).to eq(before)
    end
  end

  context "when the release has no lockfile" do
    let(:pages) { super().reject { |url, _| url.end_with?("Gemfile.lock") } }

    it "refuses and leaves the formula alone" do
      expect { update }.to raise_error(FormulaUpdater::Error, /Gemfile\.lock answered 404/)
      expect(path.read).to eq(before)
    end
  end

  it "refuses a gem that has no formula" do
    path.delete
    expect { update }.to raise_error(FormulaUpdater::Error, /no formula at/)
    expect(fetcher.urls).to be_empty
    path.write("")
  end
end
