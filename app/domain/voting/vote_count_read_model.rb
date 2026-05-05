module Voting
  class VoteCountReadModel
    def self.subscriptions
      {
        Voting::EventUpvoted => ->(event) { update_votes(event, :upvotes) },
        Voting::EventDownvoted => ->(event) { update_votes(event, :downvotes) }
      }
    end

    def self.update_votes(event, field)
      event_id = event.data.fetch(:event_id)
      
      ApplicationRecord.transaction do
        record = VoteCount.find_or_initialize_by(event_id: event_id)
        record.with_lock do
          record.increment(field)
          record.save!
        end
      end
    end
  end
end
