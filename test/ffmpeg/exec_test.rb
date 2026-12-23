# frozen_string_literal: true

require 'test_helper'

module Ffprober
  module Ffmpeg
    class ExecTest < Minitest::Test
      class FakeFinder
        attr_accessor :path
      end

      def test_output_without_ffmpeg
        finder = FakeFinder.new
        finder.path = nil
        exec = Ffprober::Ffmpeg::Exec.new(finder)

        assert_equal '', exec.ffprobe_version_output
      end

      def test_output_with_ffmpeg
        finder = FakeFinder.new
        finder.path = fake_ffprobe_version_path
        exec = Ffprober::Ffmpeg::Exec.new(finder)

        assert_equal "fake_version_output\n", exec.ffprobe_version_output
      end

      def test_json_output
        finder = FakeFinder.new
        finder.path = fake_ffprobe_output_path
        exec = Ffprober::Ffmpeg::Exec.new(finder)

        assert_equal "fake_version_output\n", exec.json_output('')
      end

      def test_ffprobe_options_without_chapter_support
        finder = FakeFinder.new
        finder.path = fake_ffprobe_version_path
        exec = Ffprober::Ffmpeg::Exec.new(finder)

        assert_equal(
          %w[-v quiet -print_format json -show_format -show_streams -show_error],
          exec.ffprobe_options
        )
      end
    end
  end
end
