# frozen_string_literal: true

module Faraday
  module Webdav
    module ConnectionMethods
      METHODS_WITH_BODY = %i[
        propfind
        proppatch
        lock
        report
        search
      ].freeze

      METHODS_WITH_QUERY = %i[
        mkcol
        copy
        unlock
        move
      ].freeze

      class << self
        def included(base)
          base::METHODS.merge(Faraday::Webdav::METHODS)
        end
      end

      METHODS_WITH_QUERY.each do |method|
        define_method(method) do |url = nil, params = nil, headers = nil, &block|
          run_request(method, url, nil, headers) do |request|
            request.params.update(params) if params
            block&.call(request)
          end
        end
      end

      METHODS_WITH_BODY.each do |method|
        define_method(method) do |url = nil, body = nil, headers = nil, &block|
          run_request(method, url, body, headers, &block)
        end
      end
    end
  end
end

Faraday::Connection.include(Faraday::Webdav::ConnectionMethods)
