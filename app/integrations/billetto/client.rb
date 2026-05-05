module Billetto
  class Client
    Error = Class.new(StandardError)

    BASE_URL = 'https://billetto.dk'

    def initialize(api_key_id:, api_key_secret:)
      @api_key_id = api_key_id
      @api_key_secret = api_key_secret
    end

    def fetch_events
      organiser_events = []
      public_events = []

      # Fetch organiser events
      response = connection.get('/api/v3/organiser/events')
      if response.success?
        organiser_events = parse_response(response.body)
      end

      # Fetch public events
      response = connection.get('/api/v3/public/events')
      if response.success?
        public_events = parse_response(response.body)
      end

      # Combine and deduplicate by ID
      (organiser_events + public_events).uniq { |e| e[:id] }
    rescue Faraday::Error => e
      raise Error, "Connection error: #{e.message}"
    end

    private

    attr_reader :api_key_id, :api_key_secret

    def connection
      @connection ||= Faraday.new(url: BASE_URL) do |conn|
        conn.headers['Api-Keypair'] = "#{api_key_id}:#{api_key_secret}"
        conn.adapter Faraday.default_adapter
      end
    end

    def parse_response(body)
      data = JSON.parse(body, symbolize_names: true)
      events = data[:data] || []
      events.map do |event|
        {
          id: event[:id],
          title: event[:title] || event[:name] || "Untitled Event",
          start_date: event[:startdate] || event[:starts_at] || Time.current,
          image_url: event[:image_link] || event[:image_url],
          description: event[:description] || ""
        }
      end
    end
  end
end
