# frozen_string_literal: true

require 'test_helper'

class Faraday::Webdav::ConnectionMethodsTest < Minitest::Test
  include Support::Fixtures

  def test_copy_sends_destination_header
    connection = build_connection do |stubs|
      stub_request(stubs, :copy, '/~fielding/index.html', headers: { 'Destination' => COPY_DESTINATION }) do
        [204, {}, '']
      end
    end

    response = connection.copy('/~fielding/index.html', nil, { 'Destination' => COPY_DESTINATION })

    assert_equal 204, response.status
  end

  def test_copy_forwards_query_params
    connection = build_connection do |stubs|
      stub_request(stubs, :copy, '/container/?overwrite=T', headers: { 'Destination' => COPY_DESTINATION }) do
        [201, {}, '']
      end
    end

    response = connection.copy('/container/', { 'overwrite' => 'T' }, { 'Destination' => COPY_DESTINATION })

    assert_equal 201, response.status
  end

  def test_move_sends_destination_header
    connection = build_connection do |stubs|
      stub_request(stubs, :move, '/~fielding/index.html', headers: { 'Destination' => MOVE_DESTINATION }) do
        [201, { 'Location' => MOVE_DESTINATION }, '']
      end
    end

    response = connection.move('/~fielding/index.html', nil, { 'Destination' => MOVE_DESTINATION })

    assert_equal 201, response.status
    assert_equal MOVE_DESTINATION, response.headers['Location']
  end

  def test_mkcol_creates_a_collection
    connection = build_connection do |stubs|
      stub_request(stubs, :mkcol, '/webdisc/xfiles/') { [201, {}, ''] }
    end

    response = connection.mkcol('/webdisc/xfiles/')

    assert_equal 201, response.status
  end

  def test_unlock_sends_lock_token_header
    connection = build_connection do |stubs|
      stub_request(stubs, :unlock, '/workspace/webdav/info.doc', headers: { 'Lock-Token' => UNLOCK_LOCK_TOKEN }) do
        [204, {}, '']
      end
    end

    response = connection.unlock('/workspace/webdav/info.doc', nil, { 'Lock-Token' => UNLOCK_LOCK_TOKEN })

    assert_equal 204, response.status
  end

  def test_propfind_sends_request_body
    connection = build_connection do |stubs|
      stub_request(stubs, :propfind, '/file', headers: { 'Depth' => '0' }, body: PROPFIND_BODY) do
        [207, {}, PROPFIND_RESPONSE_BODY]
      end
    end

    response = connection.propfind('/file', PROPFIND_BODY, { 'Depth' => '0' })

    assert_equal 207, response.status
    assert_includes response.body, 'bigbox'
  end

  def test_propfind_yields_request_to_block
    connection = build_connection do |stubs|
      stub_request(stubs, :propfind, '/file', headers: { 'Depth' => '1' }) { [207, {}, ''] }
    end

    response = connection.propfind('/file') { |request| request.headers['Depth'] = '1' }

    assert_equal 207, response.status
  end

  def test_proppatch_sends_request_body
    connection = build_connection do |stubs|
      stub_request(stubs, :proppatch, '/bar.html', body: PROPPATCH_BODY) { [207, {}, ''] }
    end

    response = connection.proppatch('/bar.html', PROPPATCH_BODY)

    assert_equal 207, response.status
  end

  def test_lock_creates_an_exclusive_write_lock
    connection = build_connection do |stubs|
      stub_request(stubs, :lock, '/workspace/webdav/proposal.doc', body: LOCK_BODY) do
        [200, { 'Lock-Token' => LOCK_TOKEN }, '']
      end
    end

    response = connection.lock('/workspace/webdav/proposal.doc', LOCK_BODY)

    assert_equal 200, response.status
    assert_equal LOCK_TOKEN, response.headers['Lock-Token']
  end

  def test_search_sends_basicsearch_body
    connection = build_connection do |stubs|
      stub_request(stubs, :search, '/remote.php/dav/', headers: { 'Content-Type' => 'text/xml' }, body: SEARCH_BODY) do
        [207, {}, '']
      end
    end

    response = connection.search('/remote.php/dav/', SEARCH_BODY, { 'Content-Type' => 'text/xml' })

    assert_equal 207, response.status
  end

  def test_report_sends_comments_query_body
    path = '/remote.php/dav/comments/files/2156'

    connection = build_connection do |stubs|
      stub_request(stubs, :report, path, headers: { 'Content-Type' => 'text/xml' }, body: REPORT_BODY) do
        [207, {}, '']
      end
    end

    response = connection.report(path, REPORT_BODY, { 'Content-Type' => 'text/xml' })

    assert_equal 207, response.status
  end

  private

  def build_connection
    stubs = Faraday::Adapter::Test::Stubs.new
    yield stubs
    Faraday::Connection.new do |builder|
      builder.adapter :test, stubs
    end
  end

  # `Faraday::Adapter::Test::Stubs#new_stub` is protected and there's no public
  # equivalent for the custom WebDAV verbs (only get/head/post/put/patch/delete/options
  # have convenience methods), so it has to be invoked directly.
  def stub_request(stubs, method, path, headers: {}, body: nil, &block)
    stubs.__send__(:new_stub, method, path, headers, body, &block)
  end
end
