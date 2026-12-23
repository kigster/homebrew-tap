# frozen_string_literal: true

RSpec.describe FormulaUpdater::Lockfile do
  subject(:lockfile) { described_class.new(text) }

  let(:text) do
    <<~LOCK
      GIT
        remote: https://example.com/forked.git
        specs:
          forked (0.1.0)

      GEM
        remote: https://rubygems.org/
        specs:
          app (1.0.0)
            bundler (>= 2)
            loop (~> 1.0)
            native
          loop (1.2.0)
            app
          native (3.0.0)
            source-only
          native (3.0.0-arm64-darwin)
          source-only (0.1.0)
          other (9.0.0)
          pre (2.0.0.rc1)

      CHECKSUMS
        native (3.0.0) sha256=#{sha("a")}
        native (3.0.0-arm64-darwin) sha256=#{sha("b")}
        app (1.0.0)
    LOCK
  end

  it "follows dependencies, circular ones included, and skips bundler" do
    expect(lockfile.closure(["app"]))
      .to eq("app" => "1.0.0", "loop" => "1.2.0", "native" => "3.0.0", "source-only" => "0.1.0")
  end

  it "reads pre-release versions" do
    expect(lockfile.closure(["pre"])).to eq("pre" => "2.0.0.rc1")
  end

  it "needs nothing for a gem without dependencies" do
    expect(lockfile.closure([])).to eq({})
  end

  it "takes the checksum of the source gem, not of a platform's" do
    expect(lockfile.checksum("native", "3.0.0")).to eq(sha("a"))
  end

  it "has no checksum where the lockfile has none" do
    expect(lockfile.checksum("app", "1.0.0")).to be_nil
  end

  it "refuses a gem that comes from git" do
    expect { lockfile.closure(["forked"]) }.to raise_error(FormulaUpdater::Error, /no RubyGems version of forked/)
  end
end
