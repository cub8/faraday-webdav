# frozen_string_literal: true

require 'sinatra/base'
require 'rackup/handler/webrick'

module Support
  class WebdavServer < Sinatra::Base
    class << self
      def webdav(verb, path, &block)
        route verb.to_s.upcase, path, &block
      end
    end

    webdav :propfind, '/file/:name' do
      content_type :xml
      name = params[:name]

      if name == 'non-existent'
        status 404
        Fixtures::PROPFIND_NOT_FOUND_RESPONSE_BODY
      else
        status 207
        Fixtures::PROPFIND_RESPONSE_BODY
      end
    end

    webdav :proppatch, '/file/:name' do
      content_type :xml
      name = params[:name]

      if name == 'non-existent'
        status 404
        Fixtures::PROPFIND_NOT_FOUND_RESPONSE_BODY
      else
        status 207
        Fixtures::PROPPATCH_RESPONSE_BODY
      end
    end

    webdav :mkcol, '/collections/:name' do
      name = params[:name]
      response_status = (name == 'already-created' ? 405 : 201)

      status response_status
    end

    webdav :lock, '/file/:name' do
      content_type :xml
      name = params[:name]

      if name == 'non-existent'
        status 404
        Fixtures::PROPFIND_NOT_FOUND_RESPONSE_BODY
      else
        headers 'Lock-Token' => Fixtures::LOCK_TOKEN
        status 200
        Fixtures::LOCK_RESPONSE_BODY
      end
    end

    webdav :unlock, '/file/:name' do
      name = params[:name]
      lock_token = env['HTTP_LOCK_TOKEN']

      if name == 'non-existent'
        status 404
      elsif lock_token == Fixtures::UNLOCK_LOCK_TOKEN
        status 204
      else
        status 400
      end
    end

    webdav :copy, '/file/:name' do
      name = params[:name]
      destination = env['HTTP_DESTINATION']

      if name == 'non-existent'
        status 404
      elsif destination == Fixtures::COPY_DESTINATION
        status 201
      else
        status 400
      end
    end

    webdav :move, '/file/:name' do
      name = params[:name]
      destination = env['HTTP_DESTINATION']

      if name == 'non-existent'
        status 404
      elsif destination == Fixtures::MOVE_DESTINATION
        status 201
      else
        status 400
      end
    end

    webdav :search, '/file/:name' do
      content_type :xml
      name = params[:name]
      return status 404 if name == 'non-existent'

      status 207
      Fixtures::SEARCH_RESPONSE_BODY
    end

    webdav :report, '/file/:name' do
      content_type :xml
      name = params[:name]
      return status 404 if name == 'non-existent'

      status 207
      Fixtures::REPORT_RESPONSE_BODY
    end
  end
end
