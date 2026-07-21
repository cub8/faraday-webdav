# frozen_string_literal: true

require 'test_helper'

class Faraday::Webdav::NetHttpIntegrationTest < Minitest::Test
  include Support::Fixtures

  def setup
    @port = 9876
    @server = Rackup::Handler::WEBrick::Server.new(
      Support::WebdavServer,
      Port:      @port,
      Logger:    WEBrick::Log.new(File::NULL),
      AccessLog: [],
    )

    @server_thread = Thread.new { @server.start }
  end

  def teardown
    @server.shutdown
    @server_thread.join
  end

  def test_mkcol_creates_directory
    response = connection.mkcol('/collections/mydir')
    assert_equal 201, response.status
    assert_equal '', response.body
  end

  def test_mkcol_tries_to_create_existing_directory
    response = connection.mkcol('/collections/already-created')
    assert_equal 405, response.status
    assert_equal '', response.body
  end

  def test_propfind_finds_file
    response = connection.propfind('/file/adam') do |req|
      req.headers['DEPTH'] = '1'
      req.body = PROPFIND_BODY
    end

    assert_equal 207, response.status
    assert_equal PROPFIND_RESPONSE_BODY, response.body
  end

  def test_propfind_cant_find_file
    response = connection.propfind('/file/non-existent') do |req|
      req.headers['DEPTH'] = '1'
      req.body = PROPFIND_BODY
    end

    assert_equal 404, response.status
    assert_equal PROPFIND_NOT_FOUND_RESPONSE_BODY, response.body
  end

  def test_proppatch_file
    response = connection.proppatch('/file/adam') do |req|
      req.body = PROPPATCH_BODY
    end

    assert_equal 207, response.status
    assert_equal PROPPATCH_RESPONSE_BODY, response.body
  end

  def test_proppatch_cant_find_file
    response = connection.proppatch('/file/non-existent') do |req|
      req.body = PROPPATCH_BODY
    end

    assert_equal 404, response.status
    assert_equal PROPFIND_NOT_FOUND_RESPONSE_BODY, response.body
  end

  def test_lock_file
    response = connection.lock('/file/adam', LOCK_BODY)

    assert_equal 200, response.status
    assert_equal LOCK_TOKEN, response.headers['lock-token']
    assert_equal LOCK_RESPONSE_BODY, response.body
  end

  def test_lock_cant_find_file
    response = connection.lock('/file/non-existent', LOCK_BODY)

    assert_equal 404, response.status
  end

  def test_unlock_file
    response = connection.unlock('/file/adam') do |req|
      req.headers['Lock-Token'] = UNLOCK_LOCK_TOKEN
    end

    assert_equal 204, response.status
    assert_equal '', response.body
  end

  def test_cant_unlock_file_with_invalid_token
    response = connection.unlock('/file/adam') do |req|
      req.headers['Lock-Token'] = 'invalid-token'
    end

    assert_equal 400, response.status
    assert_equal '', response.body
  end

  def test_unlock_cant_find_file
    response = connection.unlock('/file/non-existent') do |req|
      req.headers['Lock-Token'] = UNLOCK_LOCK_TOKEN
    end

    assert_equal 404, response.status
  end

  def test_copy_file
    response = connection.copy('/file/adam') do |req|
      req.headers['Destination'] = COPY_DESTINATION
    end

    assert_equal 201, response.status
  end

  def test_copy_invalid_destination
    response = connection.copy('/file/adam') do |req|
      req.headers['Destination'] = 'invalid'
    end

    assert_equal 400, response.status
  end

  def test_copy_cant_find_file
    response = connection.copy('/file/non-existent') do |req|
      req.headers['Destination'] = COPY_DESTINATION
    end

    assert_equal 404, response.status
  end

  def test_move_file
    response = connection.move('/file/adam') do |req|
      req.headers['Destination'] = MOVE_DESTINATION
    end

    assert_equal 201, response.status
  end

  def test_move_file_invalid_destination
    response = connection.move('/file/adam') do |req|
      req.headers['Destination'] = 'invalid'
    end

    assert_equal 400, response.status
  end

  def test_move_cant_find_file
    response = connection.move('/file/non-existent') do |req|
      req.headers['Destination'] = MOVE_DESTINATION
    end
    assert_equal 404, response.status
  end

  def test_search
    response = connection.search('/file/adam', SEARCH_BODY)

    assert_equal 207, response.status
    assert_equal SEARCH_RESPONSE_BODY, response.body
  end

  def test_search_cant_find_file
    response = connection.search('/file/non-existent', SEARCH_BODY)

    assert_equal 404, response.status
  end

  def test_report
    response = connection.report('/file/adam', REPORT_BODY)

    assert_equal 207, response.status
    assert_equal REPORT_RESPONSE_BODY, response.body
  end

  def test_report_cant_find_file
    response = connection.report('/file/non-existent', REPORT_BODY)

    assert_equal 404, response.status
  end

  private

  def connection
    ::Faraday.new("http://127.0.0.1:#{@port}") do |builder|
      builder.adapter :net_http
    end
  end
end
