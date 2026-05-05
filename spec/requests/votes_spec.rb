require 'rails_helper'

RSpec.describe "Votes", type: :request do
  let(:event) { Event.create!(billetto_id: '1', title: 'Test', start_date: Time.current + 1.day) }
  let(:event_store) { Rails.configuration.event_store }

  describe "POST /events/:event_id/votes" do
    it "records the vote if authenticated" do
      allow_any_instance_of(VotesController).to receive(:current_user_id).and_return('user_123')
      allow_any_instance_of(VotesController).to receive(:user_signed_in?).and_return(true)

      post event_votes_path(event), params: { type: 'upvote' }
      
      # Debug: check what events are in the store
      # puts "Events in store: #{event_store.read.to_a.map(&:class)}"
      
      expect(response).to redirect_to(events_path)
      expect(event_store.read.to_a.last).to be_a(Voting::EventUpvoted)
      expect(VoteCount.find_by(event_id: event.billetto_id)&.upvotes).to eq(1)
    end
  end
end
