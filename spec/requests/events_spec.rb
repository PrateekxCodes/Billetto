require 'rails_helper'

RSpec.describe "Events", type: :request do
  describe "GET /events" do
    it "renders the list of events" do
      Event.create!(
        billetto_id: '1',
        title: 'Future Event',
        start_date: Time.current + 1.day,
        description: 'Testing description'
      )
      
      get events_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Future Event')
    end
  end
end
