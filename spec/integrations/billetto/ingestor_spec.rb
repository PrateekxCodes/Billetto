require 'rails_helper'

RSpec.describe Billetto::Ingestor do
  let(:client) { instance_double(Billetto::Client) }
  let(:ingestor) { described_class.new(client: client) }
  let(:event_data) do
    [
      {
        id: '123',
        title: 'New Event',
        start_date: (Time.current + 1.day).iso8601,
        image_url: 'http://example.com/img.jpg',
        description: 'Desc'
      }
    ]
  end

  before do
    allow(client).to receive(:fetch_events).and_return(event_data)
  end

  it 'creates new events in the database' do
    expect { ingestor.ingest }.to change(Event, :count).by(1)
    
    event = Event.find_by(billetto_id: '123')
    expect(event.title).to eq('New Event')
  end

  it 'updates existing events' do
    Event.create!(billetto_id: '123', title: 'Old Title', start_date: Time.current + 1.hour)
    
    expect { ingestor.ingest }.not_to change(Event, :count)
    expect(Event.find_by(billetto_id: '123').title).to eq('New Event')
  end

  it 'skips invalid events' do
    invalid_data = [{ id: '999', title: '', start_date: Time.current - 1.day }]
    allow(client).to receive(:fetch_events).and_return(invalid_data)
    
    expect { ingestor.ingest }.not_to change(Event, :count)
  end
end
