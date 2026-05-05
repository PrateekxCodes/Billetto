require 'rails_helper'

RSpec.describe Voting do
  let(:event_id) { 'event_123' }
  let(:user_id) { 'user_456' }
  let(:event_store) { Rails.configuration.event_store }

  describe Voting::Upvote do
    it 'publishes an EventUpvoted event' do
      command = described_class.new(event_id: event_id, user_id: user_id)

      Rails.configuration.command_bus.call(command)

      events = event_store.read.stream("Event$#{event_id}").to_a
      expect(events.first).to be_a(Voting::EventUpvoted)
      expect(events.first.data).to eq({ event_id: event_id, user_id: user_id })
    end

    it 'links the vote to the user stream' do
      Rails.configuration.command_bus.call(described_class.new(event_id: event_id, user_id: user_id))

      events = event_store.read.stream("User$#{user_id}").to_a
      expect(events.first).to be_a(Voting::EventUpvoted)
      expect(events.first.data).to eq({ event_id: event_id, user_id: user_id })
    end

    it 'prevents the same user from voting twice for the same event' do
      Rails.configuration.command_bus.call(described_class.new(event_id: event_id, user_id: user_id))

      expect {
        Rails.configuration.command_bus.call(described_class.new(event_id: event_id, user_id: user_id))
      }.to raise_error(ActiveModel::ValidationError, /already voted/)
    end
  end

  describe Voting::VoteCountReadModel do
    it 'increments upvotes when an EventUpvoted event is published' do
      event = Voting::EventUpvoted.strict(data: { event_id: event_id, user_id: user_id })

      expect {
        event_store.publish(event)
      }.to change { VoteCount.find_by(event_id: event_id)&.upvotes || 0 }.by(1)
    end

    it 'increments downvotes when an EventDownvoted event is published' do
      event = Voting::EventDownvoted.strict(data: { event_id: event_id, user_id: user_id })

      expect {
        event_store.publish(event)
      }.to change { VoteCount.find_by(event_id: event_id)&.downvotes || 0 }.by(1)
    end
  end
end
