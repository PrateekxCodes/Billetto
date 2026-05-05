require "arkency/command_bus"
require_relative "../../lib/application_subscriptions"

Rails.configuration.to_prepare do
  es = RailsEventStore::Client.new
  bus = Arkency::CommandBus.new

  Voting.commands.each do |command_class|
    bus.register(command_class, ->(command) do
      command.validate!
      ApplicationRecord.transaction { command.call }
    end)
  end

  Rails.configuration.event_store = es
  Rails.configuration.command_bus = bus

  ApplicationSubscriptions.new(es).register
end
