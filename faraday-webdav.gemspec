# frozen_string_literal: true

require_relative 'lib/faraday/webdav/version'

Gem::Specification.new do |spec|
  spec.name = 'faraday-webdav'
  spec.version = Faraday::Webdav::VERSION
  spec.authors = ['Olejniczak Jeremi Jan']
  spec.email = ['tsubait8@gmail.com']

  spec.summary = 'WebDAV support for Faraday.'
  spec.description = 'Adds WebDAV HTTP methods (PROPFIND, PROPPATCH, MKCOL, COPY, MOVE, LOCK, UNLOCK, ' \
                     'REPORT, SEARCH) to Faraday connections.'
  spec.homepage = 'https://github.com/cub8/faraday-webdav'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = 'https://github.com/cub8/faraday-webdav'
  spec.metadata['changelog_uri'] = 'https://github.com/cub8/faraday-webdav/blob/main/CHANGELOG.md'
  spec.metadata['rubygems_mfa_required'] = 'true'

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore test/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.add_dependency 'faraday', '>= 2.9', '< 3'
  spec.add_dependency 'faraday-net_http', '>= 3.1.0'
end
