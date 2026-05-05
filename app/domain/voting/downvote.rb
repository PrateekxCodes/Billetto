module Voting
  class Downvote
    include Command::Executable

    attribute :event_id, :string
    attribute :user_id, :string

    validates :event_id, :user_id, presence: true
    validate :user_has_not_voted

    def call
      fact = EventDownvoted.strict(data: { event_id: event_id, user_id: user_id })
      Rails.configuration.event_store.publish(fact, stream_name: fact.stream_names.first)
    end

    private

    def user_has_not_voted
      return if event_id.blank? || user_id.blank?

      user_votes = Rails.configuration.event_store.read.stream("User$#{user_id}").to_a
      return unless user_votes.any? { |event| event.data.fetch(:event_id) == event_id }

      errors.add(:user_id, "has already voted for this event")
    end
  end
end
