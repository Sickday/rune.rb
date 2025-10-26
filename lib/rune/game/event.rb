module Rune::Game
  class Event

    attr_reader :id

    attr_reader :priority

    # Constructs a new Action object.
    # @param params [Hash] Initial parameters for the Action.
    def initialize(id, world, context, priority: :LOW, &block)
      @id = id
      @priority = priority
      @world = world
      @context = context
      @finished = false
      @worker = Fiber.new do |world, context, event|
        loop do
          yield(world, context, event)
        rescue StandardError => e
          err 'An error occurred while executing an Event!', e.message
          err e.backtrace&.join("\n")
        ensure
          finished? ? break : Fiber.yield
        end
      end
    end

    # Finishes the Event.
    def finish!
      @finished = true
    end

    # Is the Event finished?
    def finished?
      @finished
    end

    # Execute the Event.
    def execute
      @worker.resume(@world, @context, self)
    end

    def inspect
      "[id]: #{@id}\t||\t[Priority]: #{@priority}"
    end

    def <=>(other)
      Rune::Game::EVENT_PRIORITIES[@priority] <=> Rune::Game::EVENT_PRIORITIES[other.priority]
    end
  end
end

