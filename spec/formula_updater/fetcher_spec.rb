# frozen_string_literal: true

RSpec.describe FormulaUpdater::Fetcher do
  subject(:fetcher) { described_class.new(attempts: 3, pause: 0, http:) }

  let(:http) { class_double(Net::HTTP) }
  let(:found) { Net::HTTPOK.new("1.1", "200", "OK").tap { |response| allow(response).to receive(:body).and_return("é".b) } }
  let(:missing) { Net::HTTPNotFound.new("1.1", "404", "Not Found") }

  it "tries again after a 404 and after a network failure" do
    answers = [-> { missing }, -> { raise Errno::ECONNRESET }, -> { found }]
    allow(http).to receive(:get_response) { answers.shift.call }
    expect(fetcher.get("https://example.com/a")).to eq("é")
  end

  it "gives up with the last problem" do
    expect(http).to receive(:get_response).exactly(3).times.and_return(missing)
    expect { fetcher.get("https://example.com/a") }
      .to raise_error(FormulaUpdater::Error, "https://example.com/a answered 404")
  end

  [EOFError, Errno::ECONNREFUSED, SocketError, Net::OpenTimeout, Net::ReadTimeout, OpenSSL::SSL::SSLError,
   Net::ProtocolError, Net::HTTPBadResponse, Net::HTTPHeaderSyntaxError].each do |failure|
    it "tries again after #{failure}, then reports it" do
      expect(http).to receive(:get_response).exactly(3).times.and_raise(failure)
      expect { fetcher.get("https://example.com/a") }.to raise_error(FormulaUpdater::Error, /#{failure}/)
    end
  end

  it "survives a server that drops the connection" do
    server = TCPServer.new("127.0.0.1", 0)
    thread = Thread.new { loop { server.accept.close } }
    fetcher = described_class.new(attempts: 2, pause: 0)
    expect { fetcher.get("http://127.0.0.1:#{server.addr[1]}/") }.to raise_error(FormulaUpdater::Error, /failed: /)
  ensure
    thread.kill
    server.close
  end
end
