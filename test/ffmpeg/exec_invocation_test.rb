# frozen_string_literal: true

require 'test_helper'

module Ffprober
  module Ffmpeg
    # Runs Exec against scripts standing in for ffprobe to check how it is invoked.
    class ExecInvocationTest < Minitest::Test
      class FakeFinder
        attr_accessor :path
      end

      # Prints "ffprobe version <version>" for -version, otherwise one argument per line.
      ARGV_ECHO_SCRIPT = <<~SH
        #!/bin/sh
        if [ "$1" = "-version" ]; then
          echo "ffprobe version 4.0"
        else
          printf '%s\\n' "$@"
        fi
      SH

      def test_ffprobe_options_is_an_argv_array
        exec_for(ARGV_ECHO_SCRIPT) do |exec|
          assert_equal(
            %w[-v quiet -print_format json -show_format -show_streams -show_error -show_chapters],
            exec.ffprobe_options
          )
        end
      end

      def test_ffprobe_options_with_protocol_whitelist
        exec_for(ARGV_ECHO_SCRIPT) do |exec|
          assert_equal(
            %w[-protocol_whitelist http,https],
            exec.ffprobe_options(protocol_whitelist: 'http,https').last(2)
          )
        end
      end

      def test_json_output_passes_input_as_a_single_argument
        exec_for(ARGV_ECHO_SCRIPT) do |exec|
          input = 'my file; $(touch pwned) `id` \'q\' "d".mp4'
          lines = exec.json_output(input).lines(chomp: true)

          assert_equal input, lines.last
          assert_equal exec.ffprobe_options, lines[0...-1]
        end
      end

      def test_json_output_with_protocol_whitelist
        exec_for(ARGV_ECHO_SCRIPT) do |exec|
          lines = exec.json_output('http://example.com/a.mp4', protocol_whitelist: 'http,tcp').lines(chomp: true)

          assert_equal ['-protocol_whitelist', 'http,tcp', 'http://example.com/a.mp4'], lines.last(3)
        end
      end

      def test_json_output_does_not_treat_input_as_an_option
        exec_for(ARGV_ECHO_SCRIPT) do |exec|
          assert_equal './-show_error.mp4', exec.json_output('-show_error.mp4').lines(chomp: true).last
        end
      end

      def test_binary_path_with_spaces_and_shell_metacharacters
        Dir.mktmpdir do |tmp|
          dir = File.join(tmp, "dir with spaces; touch pwned; $(touch pwned) `touch pwned` '")
          FileUtils.mkdir_p(dir)
          binary = File.join(dir, 'ffprobe')
          File.write(binary, ARGV_ECHO_SCRIPT)
          File.chmod(0o755, binary)

          finder = FakeFinder.new
          finder.path = binary
          exec = Ffprober::Ffmpeg::Exec.new(finder)

          Dir.chdir(tmp) do
            assert_equal "ffprobe version 4.0\n", exec.ffprobe_version_output
            assert_equal 'video.mp4', exec.json_output('video.mp4').lines(chomp: true).last
            refute_path_exists 'pwned'
          end
        end
      end

      def test_finder_path_with_spaces
        Dir.mktmpdir do |tmp|
          dir = File.join(tmp, 'a dir with spaces')
          FileUtils.mkdir_p(dir)
          finder = Ffprober::Ffmpeg::Finder.new
          binary = File.join(dir, finder.executable_name)
          File.write(binary, ARGV_ECHO_SCRIPT)
          File.chmod(0o755, binary)

          with_env_path(dir) do
            exec = Ffprober::Ffmpeg::Exec.new(finder)

            assert_equal "ffprobe version 4.0\n", exec.ffprobe_version_output
          end
        end
      end

      private

      # Yields an Exec whose ffprobe is +script+, saved to a path containing spaces.
      def exec_for(script)
        Dir.mktmpdir('exec test') do |dir|
          binary = File.join(dir, 'ffprobe')
          File.write(binary, script)
          File.chmod(0o755, binary)
          finder = FakeFinder.new
          finder.path = binary
          exec = Ffprober::Ffmpeg::Exec.new(finder)
          yield exec
        end
      end
    end
  end
end
