# frozen_string_literal: true

lib = File.expand_path('lib', __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'ffprober/version'

Gem::Specification.new do |spec|
  spec.name          = 'ffprober'
  spec.version       = Ffprober::VERSION
  spec.authors       = ['beanieboi']
  spec.email         = ['beanie@benle.de']

  spec.description   = 'a Ruby wrapper for ffprobe'
  spec.summary       = 'a Ruby wrapper for ffprobe (part of ffmpeg)'
  spec.homepage      = 'https://github.com/beanieboi/ffprober'
  spec.license       = 'MIT'

  spec.files         = Dir[
     'CODE_OF_CONDUCT.md',
     'CONTRIBUTING.md',
     'Changes.md',
     'Gemfile',
     'ffprober.gemspec',
     'lib/**/*',
     'LICENSE',
     'README.md'
    ]
  spec.require_paths = ['lib']

  spec.required_ruby_version = '>= 3.0'

  spec.metadata = {
    'source_code_uri' => 'https://github.com/beanieboi/ffprober/tree/main',
    'changelog_uri' => 'https://github.com/beanieboi/ffprober/blob/main/Changes.md',
    'bug_tracker_uri' => 'https://github.com/beanieboi/ffprober/issues',
    'rubygems_mfa_required' => 'true'
  }
end
