module Voting
  class UpvoteEvent
    include Command::Executable

    attribute :event_id, :string
    attribute :user_id, :string

    validates :event_id, :user_id, presence: true

    def call
      Rails.configuration.event_store.publish(
        Voting::EventUpvoted.strict(data: { event_id: event_id, user_id: user_id })
      )
    end
  end

  class DownvoteEvent
    include Command::Executable

    attribute :event_id, :string
    attribute :user_id, :string

    validates :event_id, :user_id, presence: true

    def call
      Rails.configuration.event_store.publish(
        Voting::EventDownvoted.strict(data: { event_id: event_id, user_id: user_id })
      )
    end
  end
end
