require 'uri'
require 'net/http'

module Capistrano
  module SshAuthorizedKeysGithub
    # Fetches one member's public keys. A failure is returned rather than raised, so one
    # unreachable or renamed account does not stop everyone else's keys being synced.
    module MemberKeys
      Result = Struct.new(:keys, :error)

      def self.fetch(url)
        response = Net::HTTP.get_response(url)
        return Result.new(nil, "HTTP #{response.code} #{response.message}") unless response.is_a?(Net::HTTPSuccess)

        Result.new(response.body.gsub(/\r\n?/, "\n"), nil)
      rescue StandardError => e
        Result.new(nil, "#{e.class}: #{e.message}")
      end
    end
  end
end
