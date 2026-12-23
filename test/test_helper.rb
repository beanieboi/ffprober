# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
require 'simplecov'
SimpleCov.start

require 'ffprober'
require 'minitest/autorun'

def fake_ffprobe_version_path
  "#{File.expand_path(__dir__)}/fake_ffprobe_version"
end

def fake_ffprobe_output_path
  "#{File.expand_path(__dir__)}/fake_ffprobe_output"
end

def assets_path
  File.expand_path('assets', __dir__)
end

require 'tmpdir'
require 'fileutils'

# Runs the block with ENV['PATH'] set to +value+ (nil removes it), restoring it afterwards.
def with_env_path(value)
  original = ENV.fetch('PATH', nil)
  value.nil? ? ENV.delete('PATH') : ENV['PATH'] = value
  yield
ensure
  original.nil? ? ENV.delete('PATH') : ENV['PATH'] = original
end
