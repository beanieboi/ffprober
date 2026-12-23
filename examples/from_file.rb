# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'ffprober'

parser = Ffprober::Parser.from_file(File.expand_path("../test/assets/s'ample video.m4v", __dir__))
puts parser.video_streams.inspect
