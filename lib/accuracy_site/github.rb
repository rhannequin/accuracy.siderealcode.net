# frozen_string_literal: true

module AccuracySite
  class GitHub
    API_HOST = "api.github.com"
    MAX_REDIRECTS = 5

    def initialize(token: ENV["GITHUB_TOKEN"])
      @token = token
    end

    def get(url, redirects = MAX_REDIRECTS)
      uri = URI(url)
      request = Net::HTTP::Get.new(uri)
      request["Authorization"] = "Bearer #{@token}" if @token && uri.host == API_HOST

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
        http.request(request)
      end

      case response
      when Net::HTTPSuccess
        response.body
      when Net::HTTPRedirection
        raise "Too many redirects for #{url}" if redirects.zero?

        get(response.fetch("location"), redirects - 1)
      else
        raise "GET #{url} returned #{response.code}"
      end
    end
  end
end
