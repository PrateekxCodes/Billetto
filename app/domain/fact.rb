require "ruby_event_store"

class Fact < RubyEventStore::Event
  InvalidData = Class.new(ArgumentError)

  def self.strict(data:)
    validate_schema!(data)
    new(data: data)
  end

  def self.validate_schema!(data)
    expected_keys = self::SCHEMA.keys
    actual_keys = data.keys

    if actual_keys.sort != expected_keys.sort
      raise InvalidData, "expected #{expected_keys.inspect}, got #{actual_keys.inspect}"
    end

    self::SCHEMA.each do |key, klass|
      next if data.fetch(key).is_a?(klass)

      raise InvalidData, "#{key} must be a #{klass}"
    end
  end

  def stream_names
    []
  end
end
