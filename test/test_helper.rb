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

require 'socket'
require 'uri'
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

# Serves +root+ over HTTP on 127.0.0.1 (with Range support, which ffprobe uses
# to seek) and yields the base URL. Only intended for tests.
def with_http_server(root)
  server = TCPServer.new('127.0.0.1', 0)
  threads = []
  acceptor = Thread.new do
    loop do
      client = server.accept
      threads << Thread.new(client) { |socket| serve_http_request(socket, root) }
    end
  rescue IOError, Errno::EBADF
    nil
  end
  yield "http://127.0.0.1:#{server.addr[1]}"
ensure
  server&.close
  acceptor&.join
  threads&.each(&:join)
end

def serve_http_request(socket, root)
  method, target = socket.gets.to_s.split
  headers = {}
  while (line = socket.gets) && line != "\r\n"
    name, value = line.split(':', 2)
    headers[name.downcase] = value.strip
  end
  path = File.join(root, File.basename(URI.decode_www_form_component(target.to_s)))
  respond_with_file(socket, method, path, headers['range'])
rescue Errno::EPIPE, Errno::ECONNRESET
  nil
ensure
  socket.close
end

def respond_with_file(socket, method, path, range)
  unless File.file?(path)
    socket.write("HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\nConnection: close\r\n\r\n")
    return
  end

  body = File.binread(path)
  status = '200 OK'
  extra = ''
  if range && (match = range.match(/bytes=(\d+)-(\d*)/))
    first = match[1].to_i
    last = match[2].empty? ? body.bytesize - 1 : [match[2].to_i, body.bytesize - 1].min
    extra = "Content-Range: bytes #{first}-#{last}/#{body.bytesize}\r\n"
    body = body.byteslice(first..last).to_s
    status = '206 Partial Content'
  end
  socket.write("HTTP/1.1 #{status}\r\nAccept-Ranges: bytes\r\n#{extra}Content-Length: #{body.bytesize}\r\n" \
               "Connection: close\r\n\r\n")
  socket.write(body) unless method == 'HEAD'
end
