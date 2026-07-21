# frozen_string_literal: true

require 'faraday'
require_relative 'webdav/version'

module Faraday
  module Webdav
    METHODS = %i[
      copy
      lock
      mkcol
      move
      propfind
      proppatch
      unlock
      report
      search
    ].freeze
  end
end

require_relative 'webdav/connection_methods'
