module Voting
  def self.subscriptions
    [
      Voting::VoteCountReadModel.subscriptions
    ].reduce(&:merge)
  end

  def self.commands
    [
      Upvote,
      Downvote
    ]
  end

  class EventUpvoted < Fact
    SCHEMA = {
      event_id: String,
      user_id: String
    }.freeze

    def stream_names
      [ "Event$#{data.fetch(:event_id)}", "User$#{data.fetch(:user_id)}" ]
    end
  end

  class EventDownvoted < Fact
    SCHEMA = {
      event_id: String,
      user_id: String
    }.freeze

    def stream_names
      [ "Event$#{data.fetch(:event_id)}", "User$#{data.fetch(:user_id)}" ]
    end
  end
end
