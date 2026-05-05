class VotesController < ApplicationController
  before_action :authenticate_user!

  def create
    event = Event.find(params[:event_id])

    command_bus.call(build_command(event))
    redirect_to event_path(event), notice: "Vote recorded!"
  rescue ActiveModel::ValidationError => error
    redirect_to event_path(event), alert: error.model.errors.full_messages.to_sentence
  rescue ArgumentError => error
    redirect_to event_path(event), alert: error.message
  end

  private

  def build_command(event)
    command_attributes = {
      event_id: event.billetto_id,
      user_id: current_user_id
    }

    case params[:type]
    when "upvote"
      Voting::Upvote.new(**command_attributes)
    when "downvote"
      Voting::Downvote.new(**command_attributes)
    else
      raise ArgumentError, "Unsupported vote type."
    end
  end
end
