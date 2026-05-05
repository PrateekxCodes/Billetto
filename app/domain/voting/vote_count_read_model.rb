module Voting
  class VoteCountReadModel
    def self.subscriptions
      {
        Voting::EventUpvoted => Voting::VoteCountReadModel.new(:upvotes),
        Voting::EventDownvoted => Voting::VoteCountReadModel.new(:downvotes)
      }
    end

    def initialize(field)
      @field = field
    end

    def call(event)
      event_id = event.data.fetch(:event_id)
      
      ApplicationRecord.transaction do
        record = VoteCount.find_or_initialize_by(event_id: event_id)
        record.with_lock do
          record.increment(@field)
          record.save!
        end
      end
    end
  end
end
