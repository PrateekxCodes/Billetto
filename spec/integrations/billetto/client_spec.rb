require 'rails_helper'

RSpec.describe Billetto::Client do
  let(:api_key) { 'test_key' }
  let(:client) { described_class.new(api_key: api_key) }

  describe '#fetch_events' do
    let(:url) { 'https://api.billetto.com/v3/public/events' }
    let(:response_body) do
      {
        data: [
          {
            id: '123',
            attributes: {
              title: 'Billetto Event',
              start_date: '2026-10-10T10:00:00Z',
              image_url: 'http://example.com/image.jpg',
              description: 'Awesome event'
            }
          }
        ]
      }.to_json
    end

    it 'returns a list of events when successful' do
      stub_request(:get, url)
        .with(headers: { 'X-API-KEY' => api_key })
        .to_return(status: 200, body: response_body, headers: { 'Content-Type' => 'application/json' })

      events = client.fetch_events
      expect(events.first[:id]).to eq('123')
      expect(events.first[:title]).to eq('Billetto Event')
    end

    it 'raises an error when the request fails' do
      stub_request(:get, url).to_return(status: 500)
      expect { client.fetch_events }.to raise_error(Billetto::Client::Error)
    end
  end
end
