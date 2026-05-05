class ApplicationSubscriptions
  def initialize(event_store)
    @event_store = event_store
  end

  def register
    handlers.each do |event_class, handler|
      @event_store.subscribe(handler, to: [event_class])
    end

    # Global handlers (like stream linking)
    @event_store.subscribe(to: [Voting::EventUpvoted, Voting::EventDownvoted]) do |event|
      if event.respond_to?(:stream_names)
        event.stream_names.each do |stream_name|
          @event_store.link(event.event_id, stream_name: stream_name)
        end
      end
    end
  end

  private

  def handlers
    # Merging subscriptions from all modules
    top_level_subscriptions
      .merge(Voting.subscriptions)
  end

  def top_level_subscriptions
    {}
  end
end
