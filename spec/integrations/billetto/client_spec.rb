require 'rails_helper'

RSpec.describe Billetto::Client do
  let(:api_key_id) { 'test_id' }
  let(:api_key_secret) { 'test_secret' }
  let(:client) { described_class.new(api_key_id: api_key_id, api_key_secret: api_key_secret) }

  describe '#fetch_events' do
    let(:url) { 'https://billetto.dk/api/v3/organiser/events' }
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
        .with(headers: { 'Api-Keypair' => "#{api_key_id}:#{api_key_secret}" })
        .to_return(status: 200, body: response_body, headers: { 'Content-Type' => 'application/json' })

      events = client.fetch_events
      expect(events.first[:id]).to eq('123')
      expect(events.first[:title]).to eq('Billetto Event')
    end

    it 'raises an error when the request fails' do
      stub_request(:get, url).to_return(status: 500)
      # Public events fallback will also be attempted
      stub_request(:get, 'https://billetto.dk/api/v3/public/events').to_return(status: 500)
      
      expect { client.fetch_events }.to raise_error(Billetto::Client::Error)
    end
  end
end
