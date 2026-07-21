# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
require 'faraday'
require 'faraday/webdav'

require 'minitest/autorun'

require_relative 'support/webdav_server'
require_relative 'support/fixtures'
