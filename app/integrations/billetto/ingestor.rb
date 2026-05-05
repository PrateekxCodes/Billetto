module Billetto
  class Ingestor
    def initialize(client: default_client)
      @client = client
    end

    def ingest
      events = client.fetch_events

      events.each do |event_data|
        persist_event(event_data)
      end
    end

    private

    attr_reader :client

    def default_client
      Client.new(
        api_key_id: ENV["BILLETTO_ACCESS_KEY_ID"],
        api_key_secret: ENV["BILLETTO_ACCESS_KEY_SECRET"]
      )
    end

    def persist_event(data)
      event = Event.find_or_initialize_by(billetto_id: data[:id])
      event.update!(
        title: data[:title],
        start_date: data[:start_date],
        image_url: data[:image_url],
        description: data[:description],
        url: data[:url]
      )
    rescue ActiveRecord::RecordInvalid => e
      Rails.logger.error "Failed to ingest event #{data[:id]}: #{e.message}"
    end
  end
end
