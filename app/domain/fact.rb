require 'ruby_event_store'

class Fact < RubyEventStore::Event
  def self.strict(data:)
    new(data: data)
  end

  def stream_names
    []
  end
end
