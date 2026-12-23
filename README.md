# FfprobeR

a Ruby wrapper for ffprobe (which is part of ffmpeg)

ffprobe gathers information from multimedia streams and prints it in human- and machine-readable fashion.


## Installation

Add this line to your application's Gemfile:

    gem 'ffprober'

And then execute:

    $ bundle

Or install it yourself as:

    $ gem install ffprober

## Usage

    require 'ffprober'

    ffprobe = Ffprober::Parser.from_file("my_awesome_video.mp4")
    ffprobe.format.size #=> "44772490"
    ffprobe.video_streams.first.codec_name #=> "h264"

    # or parse a URL or JSON output you already have
    Ffprober::Parser.from_url("https://example.com/my_awesome_video.mp4")
    Ffprober::Parser.from_json(File.read("ffprobe_output.json"))

`ffprobe` needs to be available in your `PATH` for `from_file` and `from_url`.

`from_url` only accepts `http`, `https`, `rtmp`, `rtmps`, `rtsp`, `rtsps` and `ftp` URLs and raises `ArgumentError` otherwise. Use `from_file` for local files. ffprobe is run with `-protocol_whitelist` for URLs, so a remote playlist cannot pull in local files; this needs ffprobe 3.0 or newer. The URL is not otherwise restricted: if it comes from untrusted input, check the host yourself (e.g. to block internal addresses).

The result gives you access to `format`, `video_streams`, `audio_streams`, `subtitle_streams`, `data_streams` and `chapters`. Attributes are read dynamically from ffprobe's JSON output and are returned as ffprobe reports them (e.g. `format.size` is a String).

## FFMPEG version

ffprobe 0.9 or newer is required, `Ffprober::UnsupportedVersion` is raised for older versions. Nightly builds are accepted.

Version detection is covered by sample `ffprobe -version` outputs from 0.10.6 up to 2.7.2 and nightly builds. The test suite itself runs in CI against the current ffmpeg release provided by apt (Ubuntu) and Homebrew (macOS).

according to the [ffmpeg changelog](https://github.com/FFmpeg/FFmpeg/blob/master/Changelog) json output was added in version 0.9

[ffprobe documentation](https://www.ffmpeg.org/ffprobe.html)

## Improve FFMPEG version detection

help me collecting various version outputs of fprobe/ffmpeg

1. run `ffprobe -version` on your system
2. open an issue and send the output to me along with the expected version
3. profit

## Supported Rubies

Ffprober is tested under Ruby 3.0, 3.1, 3.2, 3.3, 3.4 and 4.0.

[![Build Status](https://github.com/beanieboi/ffprober/workflows/Ruby/badge.svg)](https://github.com/beanieboi/ffprober/actions?query=workflow%3ARuby)

## Contributors

- Michael B. Kulik
- manderson
- rmoriz

## Contributing

see [CONTRIBUTING.md][contributing]

[contributing]: https://github.com/beanieboi/ffprober/blob/main/CONTRIBUTING.md

## License

Copyright (c) 2011 Benjamin Fritsch.

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

