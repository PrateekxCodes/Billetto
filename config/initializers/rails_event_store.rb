require 'arkency/command_bus'

def configure_event_store
  es = RailsEventStore::Client.new
  
  # Register subscriptions
  Voting::VoteCountReadModel.subscriptions.each do |event_class, handler|
    es.subscribe(handler, to: [event_class])
  end

  # Link events to streams
  es.subscribe(to: [Voting::EventUpvoted, Voting::EventDownvoted]) do |event|
    if event.respond_to?(:stream_names)
      event.stream_names.each do |stream_name|
        es.link(event.event_id, stream_name: stream_name)
      end
    end
  end
  es
end

Rails.configuration.to_prepare do
  Rails.configuration.event_store = configure_event_store
  Rails.configuration.command_bus = Arkency::CommandBus.new
end
