require 'rails_helper'

RSpec.describe "Votes", type: :request do
  let(:event) { Event.create!(billetto_id: '1', title: 'Test', start_date: Time.current + 1.day) }
  let(:event_store) { Rails.configuration.event_store }

  describe "POST /events/:event_id/votes" do
    it "records the vote if authenticated" do
      allow_any_instance_of(VotesController).to receive(:current_user_id).and_return('user_123')
      allow_any_instance_of(VotesController).to receive(:user_signed_in?).and_return(true)

      post event_votes_path(event), params: { type: 'upvote' }

      expect(response).to redirect_to(event_path(event))
      expect(event_store.read.to_a.last).to be_a(Voting::EventUpvoted)
      expect(VoteCount.find_by(event_id: event.billetto_id)&.upvotes).to eq(1)
    end

    it "redirects and does not record vote if unauthenticated" do
      allow_any_instance_of(VotesController).to receive(:current_user_id).and_return(nil)
      allow_any_instance_of(VotesController).to receive(:user_signed_in?).and_return(false)

      post event_votes_path(event), params: { type: 'upvote' }

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("You must be signed in to perform this action.")

      # Ensure no event was published
      expect(event_store.read.of_type(Voting::EventUpvoted).to_a).to be_empty
    end

    it "rejects unsupported vote types" do
      allow_any_instance_of(VotesController).to receive(:current_user_id).and_return('user_123')
      allow_any_instance_of(VotesController).to receive(:user_signed_in?).and_return(true)

      post event_votes_path(event), params: { type: 'maybe' }

      expect(response).to redirect_to(event_path(event))
      expect(flash[:alert]).to eq("Unsupported vote type.")
      expect(event_store.read.of_type(Voting::EventUpvoted).to_a).to be_empty
      expect(event_store.read.of_type(Voting::EventDownvoted).to_a).to be_empty
    end
  end
end
