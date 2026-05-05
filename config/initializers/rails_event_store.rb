require 'arkency/command_bus'
require_relative '../../lib/application_subscriptions'

Rails.configuration.to_prepare do
  es = RailsEventStore::Client.new
  Rails.configuration.event_store = es
  Rails.configuration.command_bus = Arkency::CommandBus.new

  # Register subscriptions using the standard pattern
  ApplicationSubscriptions.new(es).register
end
