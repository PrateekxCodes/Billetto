require 'arkency/command_bus'

Rails.application.reloader.to_prepare do
  es = RailsEventStore::Client.new
  Rails.configuration.event_store = es
  Rails.configuration.command_bus = Arkency::CommandBus.new

  # Register subscriptions
  Voting::VoteCountReadModel.subscriptions.each do |event_class, handler|
    es.subscribe(handler, to: [event_class])
  end
end
