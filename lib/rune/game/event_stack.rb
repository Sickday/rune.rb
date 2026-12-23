module Rune::Game
  class EventStack

    # Constructs a new EventStack object.
    def initialize
      @events = []
    end

    # Begins executing Events in the stack.
    def process_events
      @events.sort!
      @events.each do |event|
        event.execute
        @events.delete(event) if event.finished?
      end
    end

    # Pushes an Event to the stack.
    # @param id [Integer] the Event ID.
    # @param world [Rune::Game::World] the World the Event is being executed in.
    # @param context [Rune::Game::Entity::Context] the Context the Event is being executed in.
    # @param priority [Symbol] the priority of the Event.
    # @param block [Proc] the block to execute.
    def push_event(id, world, context, priority, &block)
      @events << Rune::Game::Event.new(id, world, context, priority: priority, &block)
    end
  end
end


