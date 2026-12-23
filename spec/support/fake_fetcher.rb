# frozen_string_literal: true

# Answers from a hash instead of the network.
class FakeFetcher
  attr_reader :urls

  def initialize(pages)
    @pages = pages
    @urls = Queue.new
  end

  def get(url)
    urls << url
    @pages.fetch(url) { raise FormulaUpdater::Error, "#{url} answered 404" }
  end
end
