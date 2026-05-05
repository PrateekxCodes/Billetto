class VotesController < ApplicationController
  before_action :authenticate_user!

  def create
    event = Event.find(params[:event_id])
    
    command = if params[:type] == 'upvote'
                Voting::UpvoteEvent.new(event_id: event.billetto_id, user_id: current_user_id)
              else
                Voting::DownvoteEvent.new(event_id: event.billetto_id, user_id: current_user_id)
              end

    if command.valid?
      command.call
      redirect_to events_path, notice: "Vote recorded!"
    else
      redirect_to events_path, alert: "Failed to record vote."
    end
  end
end
