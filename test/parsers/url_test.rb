# frozen_string_literal: true

require 'test_helper'

module Ffprober
  module Parsers
    class UrlParserTest < Minitest::Test
      VALID_HTTP_URL = 'http://fakeurl.io/video.mp4'
      UNESCAPED_URL = 'http://fakeurl.io/video name.mp4'
      INVALID_URL = 'NOT_A_URL'
      EMBEDDED_URL = 'NOT_A_URLhttp://fakeurl.io/video.mp4NOT_A_URL'

      class FakeExec
        attr_reader :input, :protocol_whitelist

        def initialize
          @json_output = nil
        end

        def json_output(url_to_parse, protocol_whitelist: nil)
          @input = url_to_parse
          @protocol_whitelist = protocol_whitelist
          @json_output || '{}'
        end
      end

      def test_with_invalid_url
        assert_raises ArgumentError do
          UrlParser.new(INVALID_URL)
        end
      end

      def test_with_embedded_url
        assert_raises ArgumentError do
          UrlParser.new(EMBEDDED_URL)
        end
      end

      def test_with_a_http_url
        fake_exec = FakeExec.new
        http_url = VALID_HTTP_URL
        url = UrlParser.new(http_url, fake_exec)

        assert_instance_of JsonParser, url.load
      end

      def test_with_unescaped_url
        fake_exec = FakeExec.new
        http_url = UNESCAPED_URL
        url = UrlParser.new(http_url, fake_exec)

        assert_instance_of JsonParser, url.load
      end

      def test_allowed_schemes_are_frozen
        assert_predicate UrlParser::ALLOWED_SCHEMES, :frozen?
      end

      def test_allowed_schemes
        UrlParser::ALLOWED_SCHEMES.each do |scheme|
          fake_exec = FakeExec.new
          UrlParser.new("#{scheme}://fakeurl.io/video.mp4", fake_exec).load

          assert_equal "#{scheme}://fakeurl.io/video.mp4", fake_exec.input
        end
      end

      def test_uppercase_scheme_is_accepted_and_normalized
        fake_exec = FakeExec.new
        UrlParser.new('HTTP://fakeurl.io/Video.MP4', fake_exec).load

        assert_equal 'http://fakeurl.io/Video.MP4', fake_exec.input
      end

      def test_mixed_case_scheme_is_accepted
        fake_exec = FakeExec.new
        UrlParser.new('HtTpS://fakeurl.io/video.mp4', fake_exec).load

        assert_equal 'https://fakeurl.io/video.mp4', fake_exec.input
      end

      def test_rejected_schemes
        [
          'file:///etc/passwd',
          'FILE:///etc/passwd',
          'file:///localhost/video.mp4',
          'concat:/etc/passwd|/etc/hosts',
          'subfile:/etc/passwd',
          'data:text/plain;base64,AAAA',
          'pipe:0',
          'hls+http://fakeurl.io/video.m3u8',
          'crypto+http://fakeurl.io/video.mp4',
          'tcp://fakeurl.io:80',
          'udp://fakeurl.io:80',
          'gopher://fakeurl.io/'
        ].each do |url|
          error = assert_raises(ArgumentError, url) { UrlParser.new(url, FakeExec.new) }
          assert_match(/scheme|valid URL/, error.message, url)
        end
      end

      def test_rejected_scheme_message
        error = assert_raises(ArgumentError) { UrlParser.new('file:///etc/passwd', FakeExec.new) }

        assert_equal "file:///etc/passwd has an unsupported URL scheme 'file' " \
                     "(allowed: #{UrlParser::ALLOWED_SCHEMES.join(', ')})", error.message
      end

      def test_url_without_scheme_is_rejected
        ['/etc/passwd', '//fakeurl.io/video.mp4', 'fakeurl.io/video.mp4'].each do |url|
          assert_raises(ArgumentError, url) { UrlParser.new(url, FakeExec.new) }
        end
      end

      def test_load_restricts_ffprobe_protocols
        fake_exec = FakeExec.new
        UrlParser.new(VALID_HTTP_URL, fake_exec).load
        protocols = fake_exec.protocol_whitelist.split(',')

        assert_equal UrlParser::PROTOCOL_WHITELIST, fake_exec.protocol_whitelist
        assert_includes protocols, 'http'
        assert_includes protocols, 'tcp'
        assert_empty protocols & %w[file concat subfile data pipe fd unix cache async]
      end
    end
  end
end
