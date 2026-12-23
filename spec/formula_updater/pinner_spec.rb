# frozen_string_literal: true

RSpec.describe FormulaUpdater::Pinner do
  subject(:pins) { described_class.new(ruby_gems:, lockfile:).pins(names) }

  # More gems than are asked for at a time, in no order.
  let(:names) { %w[zeta b_c a-z B-a eta theta iota kappa mu nu a_b].freeze }
  let(:ruby_gems) do
    FormulaUpdater::RubyGems.new(FakeFetcher.new(names.map { |name| gem_page(name, "1.0.0", sha(1)) }.reduce(:merge)))
  end
  let(:lockfile) do
    gems = names.map { |name| "    #{name} (1.0.0)\n" }.join
    checksums = names.map { |name| "  #{name} (1.0.0) sha256=#{sha(1)}\n" }.join
    FormulaUpdater::Lockfile.new("GEM\n  specs:\n#{gems}\nCHECKSUMS\n#{checksums}")
  end

  it "pins every gem, sorted without regard to case, dashes and underscores" do
    expect(pins.map(&:name)).to eq(%w[a_b a-z B-a b_c eta iota kappa mu nu theta zeta])
  end
end
