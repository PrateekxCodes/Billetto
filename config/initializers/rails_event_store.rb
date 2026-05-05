require 'arkency/command_bus'

Rails.application.reloader.to_prepare do
  Rails.configuration.event_store = RailsEventStore::Client.new
  Rails.configuration.command_bus = Arkency::CommandBus.new
end
