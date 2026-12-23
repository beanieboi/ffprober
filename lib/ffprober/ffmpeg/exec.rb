# frozen_string_literal: true

require 'open3'

module Ffprober
  module Ffmpeg
    class Exec
      CHAPTER_SUPPORT = Gem::Version.new('2.0.0')

      def initialize(finder = Ffprober::Ffmpeg::Finder.new)
        @finder = finder
        @ffprobe_version_output = nil
      end

      # Runs ffprobe without a shell. When +protocol_whitelist+ is given it is
      # passed to ffprobe as -protocol_whitelist, limiting which protocols the
      # input (and anything it references, e.g. HLS segments) may use.
      def json_output(input, protocol_whitelist: nil)
        output, = Open3.capture2(
          @finder.path, *ffprobe_options(protocol_whitelist: protocol_whitelist), safe_input(input)
        )
        output
      end

      def ffprobe_version_output
        @ffprobe_version_output ||= if @finder.path.nil?
                                      ''
                                    else
                                      Open3.capture2(@finder.path, '-version').first
                                    end
      end

      def ffprobe_options(protocol_whitelist: nil)
        options = %w[-v quiet -print_format json -show_format -show_streams -show_error]
        options << '-show_chapters' if ffprobe_version.version >= CHAPTER_SUPPORT
        options.push('-protocol_whitelist', protocol_whitelist) if protocol_whitelist

        options
      end

      def ffprobe_version
        Ffprober::Ffmpeg::Version.new(self)
      end

      private

      # ffprobe has no "--" separator, so keep a leading dash from being read as an option.
      def safe_input(input)
        input.start_with?('-') ? File.join('.', input) : input
      end
    end
  end
end
