# frozen_string_literal: true

# Builds what RubyGems and GitHub would answer.
module Pages
  def sha(digit) = digit.to_s * 64

  def gem_page(name, version, sha256, runtime: [], **extra)
    body = { "sha" => sha256, "yanked" => false,
             "dependencies" => { "runtime" => runtime.map { |dependency| { "name" => dependency } } } }.merge(extra)
    { "https://rubygems.org/api/v2/rubygems/#{name}/versions/#{version}.json?platform=ruby" => JSON.generate(body) }
  end

  def lockfile_page(name, version, text)
    { "https://raw.githubusercontent.com/kigster/#{name}/v#{version}/Gemfile.lock" => text }
  end

  def resource(name, version, sha256)
    <<-RUBY
  resource "#{name}" do
    url "https://rubygems.org/downloads/#{name}-#{version}.gem"
    sha256 "#{sha256}"
  end
    RUBY
  end

  def formula(version, sha256, *resources)
    blocks = resources.join("\n").chomp
    <<~RUBY
      class Widget < Formula
        url "https://rubygems.org/downloads/widget-#{version}.gem"
        sha256 "#{sha256}"

        depends_on "ruby"

        # Pinned.
      #{blocks}

        def install
          resources.each { |dependency| system "gem", "install", dependency.cached_download }
        end
      end
    RUBY
  end
end
