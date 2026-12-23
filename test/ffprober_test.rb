# frozen_string_literal: true

require 'test_helper'
require 'uri'

class FfproberTest < Minitest::Test
  def test_json_input
    ffprobe = Ffprober::Parser.from_json(
      File.read('test/assets/sample video.json')
    )

    assert_equal 'test/assets/sample video.m4v', ffprobe.format.filename

    assert_equal '44100', ffprobe.audio_streams.first.sample_rate
    assert_equal 1, ffprobe.audio_streams.count

    assert_equal 1, ffprobe.subtitle_streams.count
    assert_equal 'eng', ffprobe.subtitle_streams.first.tags[:language]

    assert_equal 1, ffprobe.video_streams.count
    assert_equal 480, ffprobe.video_streams.first.width

    assert_equal 3, ffprobe.chapters.count
    assert_equal '1/1000', ffprobe.chapters.first.time_base

    assert_equal 3, ffprobe.json[:streams].count # json raw access
  end

  def test_file_input
    skip unless Ffprober::FfprobeVersion.valid?

    ffprobe = Ffprober::Parser.from_file(
      'test/assets/301 extracting a ruby gem.m4v'
    )

    assert_equal(
      'test/assets/301 extracting a ruby gem.m4v',
      ffprobe.format.filename
    )

    assert_equal '44100', ffprobe.audio_streams.first.sample_rate
    assert_equal 1, ffprobe.audio_streams.count

    assert_equal 0, ffprobe.subtitle_streams.count

    assert_equal 1, ffprobe.video_streams.count
    assert_equal 480, ffprobe.video_streams.first.width

    assert_equal 0, ffprobe.chapters.count

    assert_equal 2, ffprobe.json[:streams].count # json raw access
  end

  def test_url_input
    skip unless Ffprober::FfprobeVersion.valid?

    with_http_server(assets_path) do |base_url|
      url = "#{base_url}/#{'301 extracting a ruby gem.m4v'.gsub(' ', '%20')}"

      ffprobe = Ffprober::Parser.from_url(url)

      assert_equal(url, ffprobe.format.filename)

      assert_equal '44100', ffprobe.audio_streams.first.sample_rate
      assert_equal 1, ffprobe.audio_streams.count

      assert_equal 0, ffprobe.subtitle_streams.count

      assert_equal 1, ffprobe.video_streams.count
      assert_equal 480, ffprobe.video_streams.first.width

      assert_equal 0, ffprobe.chapters.count

      assert_equal 2, ffprobe.json[:streams].count # json raw access
    end
  end

  def test_url_input_with_uppercase_scheme
    skip unless Ffprober::FfprobeVersion.valid?

    with_http_server(assets_path) do |base_url|
      url = "#{base_url.sub('http', 'HTTP')}/#{'301 extracting a ruby gem.m4v'.gsub(' ', '%20')}"

      ffprobe = Ffprober::Parser.from_url(url)

      assert_equal 1, ffprobe.video_streams.count
    end
  end

  def test_url_input_rejects_local_schemes
    skip unless Ffprober::FfprobeVersion.valid?

    path = File.join(assets_path, '301 extracting a ruby gem.m4v')

    [path, "file://#{path}", "concat:#{path}"].each do |url|
      assert_raises(ArgumentError, url) { Ffprober::Parser.from_url(url) }
    end
  end

  # test/assets/segment.ts is a 1 second, 64x64 MPEG-2 video MPEG-TS segment (HLS
  # only accepts .ts-style segments), generated with:
  #   ffmpeg -f lavfi -i color=c=blue:s=64x64:r=5:d=1 -c:v mpeg2video -b:v 100k -f mpegts segment.ts
  #
  # ffprobe 7.x skips a refused segment and reports a placeholder video stream
  # (width 0) instead of failing, while 9.x raises, so the assertion accepts both
  # but requires that no real data from the local segment is returned.
  def test_url_input_does_not_follow_hls_playlist_to_local_files
    skip unless Ffprober::FfprobeVersion.valid?

    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'local.m3u8'), <<~M3U8)
        #EXTM3U
        #EXT-X-VERSION:3
        #EXT-X-TARGETDURATION:10
        #EXTINF:1.0,
        file://#{File.join(assets_path, 'segment.ts')}
        #EXT-X-ENDLIST
      M3U8

      with_http_server(dir) do |base_url|
        url = "#{base_url}/local.m3u8"

        # Control: with `file` allowed the segment is readable, so the check below is meaningful.
        allowed = "#{Ffprober::Parsers::UrlParser::PROTOCOL_WHITELIST},file"
        output = Ffprober::Ffmpeg::Exec.new.json_output(url, protocol_whitelist: allowed)
        control_video = JSON.parse(output)['streams'].find { |stream| stream['codec_type'] == 'video' }

        assert_equal 64, control_video['width']

        begin
          streams = Ffprober::Parser.from_url(url).video_streams
        rescue Ffprober::FfprobeError
          streams = []
        end

        assert_empty(streams.select { |stream| stream.width.to_i.positive? })
      end
    end
  end

  def test_error_response
    skip unless Ffprober::FfprobeVersion.valid?

    err = assert_raises Ffprober::FfprobeError do
      Ffprober::Parser.from_url('http://localhost/notarealfile.mp4')
    end
    assert_equal('Ffprobe responded with: ' \
                 "Connection refused (-#{Errno::ECONNREFUSED::Errno})", err.message)
  end
end
