require 'spec_helper'
require 'capistrano/ssh_authorized_keys_github/member_keys'

RSpec.describe Capistrano::SshAuthorizedKeysGithub::MemberKeys do
  let(:url) { URI('https://github.com/alice.keys') }

  def http_response(klass, code, body, message = 'OK')
    response = klass.new('1.1', code, message)
    allow(response).to receive(:body).and_return(body)
    response
  end

  it 'returns the keys with line endings normalised' do
    allow(Net::HTTP).to receive(:get_response).with(url)
      .and_return(http_response(Net::HTTPOK, '200', "ssh-ed25519 AAAA\r\nssh-rsa BBBB\r\n"))

    expect(described_class.fetch(url)).to eq(described_class::Result.new("ssh-ed25519 AAAA\nssh-rsa BBBB\n", nil))
  end

  it 'reports the status of an unsuccessful response instead of raising' do
    allow(Net::HTTP).to receive(:get_response).with(url)
      .and_return(http_response(Net::HTTPNotFound, '404', '<html>…</html>', 'Not Found'))

    result = described_class.fetch(url)

    expect(result.keys).to be_nil
    expect(result.error).to eq('HTTP 404 Not Found')
  end

  it 'reports a network error instead of raising' do
    allow(Net::HTTP).to receive(:get_response).with(url).and_raise(Net::OpenTimeout, 'execution expired')

    result = described_class.fetch(url)

    expect(result.keys).to be_nil
    expect(result.error).to eq('Net::OpenTimeout: execution expired')
  end
end
