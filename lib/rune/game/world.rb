module Rune::Game
  # A World Instance object models a virtual game world. The Instance object manages mobs, events, and most of all the game logic processing.
  class World
    include Rune::Core::Identifiable
    include Rune::Logger::Logging

    using Rune::Patches::IntegerRefinements

    # @!attribute [r] players
    # @return [SortedSet] a collection of Contexts for players.
    attr_reader :players

    # @!attribute [r] mobs
    # @return [Array] a collection of Contexts for mobs.
    attr_reader :mobs

    # Called when a new World Instance is created
    def initialize
      @players = Rune::Game::Entity::List.new
      @mobs = Rune::Game::Entity::List.new
      @events = Rune::Game::EventStack.new
      setup_tick
    end

    def inspect
      info "[Players]: #{@players.length}/#{Rune::Game::Container.player.max_contexts} || [Mobs]: #{@mobs.length}/#{Rune::Game::Container.mob.max_mobs}"
    end

    def process
      @events.process_events
      # Update regions
    end

    # Receives a client and attempts to authorize the login attempt. If the client is valid, a Context entity is created and added to the <@entities> collection. If the client is invalid, an appropriate response is dispatched to the client before the connection is closed by the client.
    # @param client [Rune::Network::Session] the client that is attempting to login
    def receive(client)
      info "Receiving user #{client.metadata[:session][:username].capitalize}"

      profile = Rune::Database::Models::PlayerProfile.fetch_profile(client.metadata[:session][:username])
      first_login = false

      if profile.nil?
        Rune::Database::Models::PlayerProfile.insert(username: client.metadata[:session][:username],
                                                     password: client.metadata[:session][:password])
        profile = Rune::Database::Models::PlayerProfile.fetch_profile(client.metadata[:session][:username])
        first_login = true
      end

      idx = @players.free_index
      if idx.nil?
        error "No free slots available! Rejecting new player."
        client.disconnect(reason: :full)
      else
        ctx = Rune::Game::Entity::Context.new(client, profile)
        ctx.attach_to(self, idx)
        ctx.login(first_login)
        @players[idx] = ctx
      end
    rescue IndexError => e
      warn "An error occurred while receiving profile!", e.message
      client.disconnect(reason: :login)
    end

    # Removes a context mob from the Instance#entities hash, then calls Context#logout on the specified mob to ensure a logout is performed.
    # @param context [Rune::Game::Entity::Context] the context mob to release
    def release(context)
      @players.delete(context)
      info "Released Context for #{context.profile.username.capitalize}"
    end

    def closed?
      @closed
    end

    # The current up-time for the server.
    def up_time
      (Process.clock_gettime(Process::CLOCK_MONOTONIC) - (@start[:time])).round(3).to_i.to_ftime
    end

    def shutdown
      # release all contexts
      @players.each { |context| context.logout(disconnect: true) }

      @scheduler.shutdown
      # Rune::World::Instance.dump(self)
      @closed = true
    ensure
      info "World [#{signature}] [Up-time: #{up_time}]"
    end

    def update(time, _, exception)
      if exception
        error "Pulse failed at [#{time}] with error: #{exception.inspect}"
      else
        info "Current average pulse duration [#{average_tick}]" if (@ticks[:durations].length % 32).zero?
      end
    ensure
      update_tick(time)
    end

    # A pulse operation executes every 600ms. This operation informs each Context of the current state of the world.
    def pulse
      return if @players.empty?

      players = @players.to_a.select(&:prepare)      # move, and drop anyone who left
      herd = Rune::Game::Entity::Herd.new(players)
      players.each { |player| player.sync(herd) }  # compare and send
      players.each(&:finish)                         # reset
    end

    def average_tick
      last_three = @ticks[:durations].last(3)
      (last_three.reduce(:+) / last_three.length).round(4)
    end

    private

    def update_tick(time)
      @ticks[:durations].clear if @ticks[:durations].length >= 48
      @ticks[:durations] << (time - @ticks[:last_completion])
      @ticks[:last_completion] = time
    end


    def setup_tick
      @scheduler = Concurrent::TimerTask.new(execution_interval: 0.600) do
        pulse
      rescue StandardError => e
        error "An error occurred while pulsing World: #{@signature}", e.message, e.backtrace&.join("\n")
      end

      @scheduler.add_observer(self)
      @scheduler.execute

      @ticks = { count: 0, durations: [], last_completion: Time.now }
      @start = { time: Process.clock_gettime(Process::CLOCK_MONOTONIC), stamp: Time.now }
    end
  end
end