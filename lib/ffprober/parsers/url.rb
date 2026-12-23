# frozen_string_literal: true

require 'uri'

module Ffprober
  module Parsers
    class UrlParser
      VALID_URI_REGEX = if RUBY_VERSION >= '3.2.0'
                          /\A#{URI::RFC2396_PARSER.make_regexp}\z/
                        else
                          /\A#{URI::DEFAULT_PARSER.make_regexp}\z/
                        end

      # ffprobe also understands schemes such as file:, concat:, subfile:, data:
      # and pipe: that read local resources, so only network schemes are accepted.
      ALLOWED_SCHEMES = %w[http https rtmp rtmps rtsp rtsps ftp].freeze

      # Protocols ffprobe may use for a URL input, including the ones the
      # allowed schemes need internally (tcp/tls/crypto, rtp/udp for rtsp).
      # Notably absent: file, concat, subfile, data, pipe.
      PROTOCOL_WHITELIST = %w[
        http https httpproxy tcp tls crypto
        rtmp rtmps
        rtsp rtsps rtp srtp udp
        ftp
      ].join(',').freeze

      SCHEME_REGEX = /\A([A-Za-z][A-Za-z0-9+.-]*):/

      def initialize(url_to_parse, exec = Ffprober::Ffmpeg::Exec.new)
        raise ArgumentError, "#{url_to_parse} is not a valid URL" unless valid_url?(url_to_parse)

        scheme = url_to_parse[SCHEME_REGEX, 1].downcase
        unless ALLOWED_SCHEMES.include?(scheme)
          raise ArgumentError,
                "#{url_to_parse} has an unsupported URL scheme '#{scheme}' " \
                "(allowed: #{ALLOWED_SCHEMES.join(', ')})"
        end

        @url_to_parse = url_to_parse.sub(SCHEME_REGEX, "#{scheme}:")
        @exec = exec
      end

      def load
        JsonParser.new(@exec.json_output(@url_to_parse, protocol_whitelist: PROTOCOL_WHITELIST))
      end

      private

      def valid_url?(url)
        url.gsub(' ', '%20') =~ VALID_URI_REGEX
      end
    end
  end
end
