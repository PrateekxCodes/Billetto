module Billetto
  class Client
    Error = Class.new(StandardError)

    BASE_URL = "https://billetto.dk"

    def initialize(api_key_id:, api_key_secret:)
      @api_key_id = api_key_id
      @api_key_secret = api_key_secret
    end

    def fetch_events
      response = connection.get("/api/v3/public/events", { limit: 100 })
      raise Error, "Billetto API returned #{response.status}" unless response.success?

      parse_response(response.body)
    rescue Faraday::Error => error
      raise Error, "Billetto API connection error: #{error.message}"
    rescue JSON::ParserError => error
      raise Error, "Billetto API returned invalid JSON: #{error.message}"
    end

    private

    attr_reader :api_key_id, :api_key_secret

    def connection
      @connection ||= Faraday.new(url: BASE_URL) do |conn|
        conn.headers["Api-Keypair"] = "#{api_key_id}:#{api_key_secret}"
        conn.adapter Faraday.default_adapter
      end
    end

    def parse_response(body)
      data = JSON.parse(body, symbolize_names: true)
      events = data[:data] || []
      events.filter_map do |event|
        attrs = event[:attributes] || event
        mapped = {
          id: event[:id],
          title: attrs[:title] || attrs[:name],
          start_date: attrs[:startdate] || attrs[:starts_at] || attrs[:start_date],
          image_url: attrs[:image_link] || attrs[:image_url],
          description: attrs[:description] || "",
          url: attrs[:url] || attrs[:public_url]
        }

        mapped if mapped.values_at(:id, :title, :start_date).all?(&:present?)
      end
    end
  end
end
