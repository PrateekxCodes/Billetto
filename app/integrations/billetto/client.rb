module Billetto
  class Client
    Error = Class.new(StandardError)

    BASE_URL = 'https://api.billetto.com/v3'

    def initialize(api_key:)
      @api_key = api_key
    end

    def fetch_events
      response = connection.get('/v3/public/events')
      
      unless response.success?
        raise Error, "Failed to fetch events: #{response.status}"
      end

      parse_response(response.body)
    rescue Faraday::Error => e
      raise Error, "Connection error: #{e.message}"
    end

    private

    attr_reader :api_key

    def connection
      @connection ||= Faraday.new(url: 'https://api.billetto.com') do |conn|
        conn.headers['X-API-KEY'] = api_key
        conn.adapter Faraday.default_adapter
      end
    end

    def parse_response(body)
      data = JSON.parse(body, symbolize_names: true)
      data[:data].map do |event|
        {
          id: event[:id],
          title: event[:attributes][:title],
          start_date: event[:attributes][:start_date],
          image_url: event[:attributes][:image_url],
          description: event[:attributes][:description]
        }
      end
    end
  end
end
