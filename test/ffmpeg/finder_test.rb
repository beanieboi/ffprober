# frozen_string_literal: true

require 'test_helper'

module Ffprober
  module Ffmpeg
    class FinderTest < Minitest::Test
      def test_finder
        Ffprober::Ffmpeg::Finder.new
      end

      def test_executable_name
        assert_equal 'ffprobe', test_finder.executable_name
      end

      def test_no_search_paths_constant
        refute_includes Ffprober::Ffmpeg::Finder.constants, :SEARCH_PATHS
      end

      def test_path_when_path_env_is_unset
        with_env_path(nil) do
          assert_raises(Ffprober::NoFfprobeFound) { test_finder.path }
        end
      end

      def test_path_when_path_env_is_empty
        with_env_path('') do
          assert_raises(Ffprober::NoFfprobeFound) { test_finder.path }
        end
      end

      def test_ffprobe_version_is_not_valid_when_path_env_is_unset
        with_env_path(nil) do
          refute_predicate Ffprober::FfprobeVersion, :valid?
        end
      end

      def test_path_env_is_read_at_lookup_time
        Dir.mktmpdir do |dir|
          finder = test_finder

          with_env_path(dir) do
            assert_raises(Ffprober::NoFfprobeFound) { finder.path }
          end

          binary = File.join(dir, finder.executable_name)
          File.write(binary, "#!/bin/sh\n")
          File.chmod(0o755, binary)

          with_env_path(['/nonexistent', dir].join(File::PATH_SEPARATOR)) do
            assert_equal File.expand_path(binary), finder.path
          end
        end
      end

      def test_empty_path_entries_are_ignored
        Dir.mktmpdir do |dir|
          finder = test_finder
          Dir.chdir(dir) do
            File.write(finder.executable_name, "#!/bin/sh\n")
            File.chmod(0o755, finder.executable_name)

            with_env_path(File::PATH_SEPARATOR) do
              assert_raises(Ffprober::NoFfprobeFound) { finder.path }
            end
          end
        end
      end
    end
  end
end
