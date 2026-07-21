# frozen_string_literal: true

module Support
  module Fixtures
    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.1.3
    PROPFIND_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:propfind xmlns:D="DAV:">
        <D:prop xmlns:R="http://ns.example.com/boxschema/">
          <R:bigbox/>
          <R:author/>
        </D:prop>
      </D:propfind>
    XML

    PROPFIND_RESPONSE_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:multistatus xmlns:D="DAV:">
        <D:response xmlns:R="http://ns.example.com/boxschema/">
          <D:href>http://www.example.com/file</D:href>
          <D:propstat>
            <D:prop>
              <R:bigbox><R:BoxType>Box type A</R:BoxType></R:bigbox>
              <R:author><R:Name>J.J. Johnson</R:Name></R:author>
            </D:prop>
            <D:status>HTTP/1.1 200 OK</D:status>
          </D:propstat>
        </D:response>
      </D:multistatus>
    XML

    PROPFIND_NOT_FOUND_RESPONSE_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8"?>
      <D:error xmlns:d="DAV:" xmlns:s="http://ns.example.com/boxschema">
        <s:message>File with this name could not be located</s:message>
      </D:error>
    XML

    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.2.2
    PROPPATCH_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:propertyupdate xmlns:D="DAV:"
              xmlns:Z="http://ns.example.com/standards/z39.50/">
        <D:set>
          <D:prop>
            <Z:Authors>
              <Z:Author>Jim Whitehead</Z:Author>
              <Z:Author>Roy Fielding</Z:Author>
            </Z:Authors>
          </D:prop>
        </D:set>
        <D:remove>
          <D:prop><Z:Copyright-Owner/></D:prop>
        </D:remove>
      </D:propertyupdate>
    XML

    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.2.2
    PROPPATCH_RESPONSE_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:multistatus xmlns:D="DAV:" xmlns:Z="http://ns.example.com/standards/z39.50/">
        <D:response>
          <D:href>http://www.example.com/file</D:href>
          <D:propstat>
            <D:prop>
              <Z:Authors/>
            </D:prop>
            <D:status>HTTP/1.1 200 OK</D:status>
          </D:propstat>
          <D:propstat>
            <D:prop>
              <Z:Copyright-Owner/>
            </D:prop>
            <D:status>HTTP/1.1 200 OK</D:status>
          </D:propstat>
        </D:response>
      </D:multistatus>
    XML

    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.10.7
    LOCK_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:lockinfo xmlns:D='DAV:'>
        <D:lockscope><D:exclusive/></D:lockscope>
        <D:locktype><D:write/></D:locktype>
        <D:owner>
          <D:href>http://example.org/~ejw/contact.html</D:href>
        </D:owner>
      </D:lockinfo>
    XML

    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.10.7
    LOCK_RESPONSE_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:prop xmlns:D="DAV:">
        <D:lockdiscovery>
          <D:activelock>
            <D:locktype><D:write/></D:locktype>
            <D:lockscope><D:exclusive/></D:lockscope>
            <D:depth>Infinity</D:depth>
            <D:owner>
              <D:href>http://example.org/~ejw/contact.html</D:href>
            </D:owner>
            <D:timeout>Second-4100000000</D:timeout>
            <D:locktoken>
              <D:href>urn:uuid:e71d4fae-5dec-22d6-fea5-00a0c91e6be4</D:href>
            </D:locktoken>
            <D:lockroot>
              <D:href>http://www.example.com/file</D:href>
            </D:lockroot>
          </D:activelock>
        </D:lockdiscovery>
      </D:prop>
    XML

    LOCK_TOKEN = '<urn:uuid:e71d4fae-5dec-22d6-fea5-00a0c91e6be4>'

    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.11.2
    UNLOCK_LOCK_TOKEN = '<urn:uuid:a515cfa4-5da4-22e1-f5b5-00a0451e6bf7>'

    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.8.6
    COPY_DESTINATION = 'http://www.example.com/users/f/fielding/index.html'

    # https://datatracker.ietf.org/doc/html/rfc4918#section-9.9.5
    MOVE_DESTINATION = 'http://www.example.com/users/f/fielding/index.html'

    # https://docs.nextcloud.com/server/stable/developer_manual/client_apis/WebDAV/search.html
    SEARCH_BODY = <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <d:searchrequest xmlns:d="DAV:" xmlns:oc="http://owncloud.org/ns">
        <d:basicsearch>
          <d:select>
            <d:prop>
              <oc:fileid/>
              <d:getcontenttype/>
            </d:prop>
          </d:select>
          <d:from>
            <d:scope>
              <d:href>/files/test</d:href>
              <d:depth>infinity</d:depth>
            </d:scope>
          </d:from>
          <d:where>
            <d:like>
              <d:prop><d:getcontenttype/></d:prop>
              <d:literal>text/%</d:literal>
            </d:like>
          </d:where>
        </d:basicsearch>
      </d:searchrequest>
    XML

    SEARCH_RESPONSE_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8"?>
      <d:multistatus xmlns:d="DAV:" xmlns:oc="http://owncloud.org/ns">
        <d:response>
          <d:href>/files/test/document.txt</d:href>
          <d:propstat>
            <d:prop>
              <oc:fileid>00000001</oc:fileid>
              <d:getcontenttype>text/plain</d:getcontenttype>
            </d:prop>
            <d:status>HTTP/1.1 200 OK</d:status>
          </d:propstat>
        </d:response>
      </d:multistatus>
    XML

    # https://docs.nextcloud.com/server/stable/developer_manual/client_apis/WebDAV/comments.html
    REPORT_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:report xmlns:D="DAV:" xmlns:oc="http://owncloud.org/ns">
        <oc:limit>5</oc:limit>
        <oc:offset>0</oc:offset>
        <oc:datetime>2016-01-18 22:10:30</oc:datetime>
      </D:report>
    XML

    REPORT_RESPONSE_BODY = <<~XML
      <?xml version="1.0" encoding="utf-8" ?>
      <D:multistatus xmlns:D="DAV:" xmlns:oc="http://owncloud.org/ns">
        <D:response>
          <D:href>/files/test</D:href>
          <D:propstat>
            <D:prop>
              <oc:id>1</oc:id>
              <oc:message>Sample comment</oc:message>
            </D:prop>
            <D:status>HTTP/1.1 200 OK</D:status>
          </D:propstat>
        </D:response>
      </D:multistatus>
    XML
  end
end
