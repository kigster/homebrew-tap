# frozen_string_literal: true

require "net/http"
require "openssl"
require "uri"

module FormulaUpdater
  # Downloads text over HTTPS. For a few minutes after a release, some RubyGems
  # CDN nodes still answer 404 for it, so a failure is tried again.
  class Fetcher
    # What a broken connection or answer raises. A dropped connection is an
    # `EOFError`, which is an `IOError` and not a `SystemCallError`.
    FAILURES = [
      SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError,
      Net::ProtocolError, Net::HTTPBadResponse, Net::HTTPHeaderSyntaxError
    ].freeze

    # @param attempts [Integer] how often to ask before giving up
    # @param pause [Numeric] seconds between two attempts
    # @param http [#get_response] injected by the specs
    def initialize(attempts: 4, pause: 3, http: Net::HTTP)
      @attempts = attempts
      @pause = pause
      @http = http
    end

    # @param url [String]
    # @return [String] the body
    # @raise [Error] when every attempt fails
    def get(url)
      problem = nil
      attempts.times do |attempt|
        sleep(pause) if attempt.positive?
        response = http.get_response(URI(url))
        return response.body.dup.force_encoding(Encoding::UTF_8) if response.is_a?(Net::HTTPSuccess)

        problem = "answered #{response.code}"
      rescue *FAILURES => e
        problem = "failed: #{e.class}: #{e.message}"
      end
      raise Error, "#{url} #{problem}"
    end

    private

    # @return [Integer]
    attr_reader :attempts

    # @return [Numeric]
    attr_reader :pause

    # @return [#get_response]
    attr_reader :http
  end
end
