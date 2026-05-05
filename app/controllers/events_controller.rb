class EventsController < ApplicationController
  def index
    @events = Event.order(start_date: :asc)
    @vote_counts = VoteCount.where(event_id: @events.pluck(:billetto_id)).index_by(&:event_id)
  end
end
