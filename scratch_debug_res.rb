require_relative 'config/environment'

es = Rails.configuration.event_store
event_id = 'test_123'
user_id = 'user_456'

# Check if subscriptions are registered
puts "Subscriptions: #{es.subscribers_for(Voting::EventUpvoted).map(&:class)}"

event = Voting::EventUpvoted.strict(data: { event_id: event_id, user_id: user_id })
es.publish(event)

puts "All events: #{es.read.all.to_a.map(&:class)}"
puts "Event stream: #{es.read.stream("Event$#{event_id}").to_a.map(&:class)}"
