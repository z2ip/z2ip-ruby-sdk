require 'json'
require 'net/http'
require 'uri'

module Z2ip
  class ApiError < StandardError
    attr_reader :status, :body
    def initialize(status, body)
      @status, @body = status, body
      super("Z2IP API returned HTTP #{status}")
    end
  end

  class Client
    def initialize(api_key, base_url: 'https://z2ip.com/api/v1', timeout: 60)
      @api_key, @base_url, @timeout = api_key, base_url.sub(%r{/+$}, ''), timeout
    end

    def request(method, path, body = nil)
      uri = URI(@base_url + path)
      request = Net::HTTP.const_get(method.capitalize).new(uri)
      request['X-API-Key'] = @api_key
      request['Accept'] = request['Content-Type'] = 'application/json'
      request.body = JSON.generate(body) unless body.nil?
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https', open_timeout: @timeout, read_timeout: @timeout) { |http| http.request(request) }
      raise ApiError.new(response.code.to_i, response.body) unless response.is_a?(Net::HTTPSuccess)
      JSON.parse(response.body)
    end

    def list_ip_rules()
      request('GET', '/resources/dynamic/ip-lists')
    end

    def add_ip_rules(body)
      request('POST', '/resources/dynamic/ip-lists/add', body)
    end

    def delete_ip_rules(body)
      request('POST', '/resources/dynamic/ip-lists/delete', body)
    end

    def list_blocked_domains()
      request('GET', '/resources/dynamic/blocked-domains')
    end

    def add_blocked_domain(body)
      request('POST', '/resources/dynamic/blocked-domains/add', body)
    end

    def delete_blocked_domain(body)
      request('POST', '/resources/dynamic/blocked-domains/delete', body)
    end

    def update_ip_remark(body)
      request('PATCH', '/resources/dynamic/ip-lists/remark', body)
    end

    def update_domain_remark(body)
      request('PATCH', '/resources/dynamic/blocked-domains/remark', body)
    end
  end
end
