module Rune::Protocol::Encoders

  class ContextSynchronization < Rune::Network::Packet
    include Rune::Logger::Logging

    # Called when a new Synchronization is created
    # @param context [Rune::Game::Entity::Context] the Context entity to Synchronize
    def initialize(context)
      super('', op_code: 90, type: :VARIABLE_SHORT)

      # Write Context entity movement
      encode_movement(context)

      # Write the existing local list size
      @buffer.encode_bits(0, 8)

      unless context.locals[:players].empty?
        # write the local list for the context.
        encode_locals(context.state.buffer, context, context.world)

        # Update the local list
        update_locals(context.state.buffer, context, context.world)
      end

      if context.state_update?
        # Write 2047 in 11 bits to indicate we're no longer updating the list.
        @buffer.encode_bits(2047, 11)

        # Switch to byte access
        @buffer.finish_bits

        # Push the bytes from the state block.
        @buffer << context.state.buffer
      end
    end

    private

    # Write an update to a context player's local list
    # @param state [Rune::Network::Packet] the state message to encode to state blocks to
    # @param context [Rune::Game::Entity::Context] the context to encode the update for
    def encode_locals(state, context, world)
      # Write the current list
      context.locals[:players].each do |ctx_idx|
        next if ctx_idx == context.index

        # Fetch the context by it's index.
        ctx = world.players[ctx_idx]

        if ctx.nil? ||
          ctx.flags[:teleport?] ||
          ctx.client.metadata[:stage] == :logged_out ||
          !ctx.position[:current].in_view?(context.position[:current])

          # Write the actual removal bits
          @buffer.encode_bits(1, 1)
          @buffer.encode_bits(3, 2)

          # Remove the contexts from each other's local list
          context.locals[:players].delete(ctx_idx)
          ctx.locals[:players].delete(context.index) unless ctx.nil?
        else
          # Write the movement and state for the context.
          encode_movement(ctx) unless ctx.nil?
          state.encode_state(ctx) unless ctx.nil?
        end
      end
    end

    def update_locals(state, context, world)
      world.entities[:players].each do |idx, ctx|
        # Break from this loop if the list is already full
        break if context.locals[:players].length >= 0xff

        # Skip this iteration if certain criteria are met
        next if ctx.flags[:teleport] || # Context is teleporting
                context.locals[:players].include?(idx) || # Context is already on the list
                ctx.client.stage == :logged_out || # Context is logged out
                !context.position[:current].within_view?(ctx.position[:current]) || # Context isn't in view
                context.index == ctx.index # Context is self

        # Add this new index to the local list
        context.locals[:players] << idx unless context.locals[:players].include?(idx)
        # Write the context
        encode_new_context(ctx, context)
        # Write the context's state
        state.encode_state(ctx)
      end
    end

    # Writes a new context to the message
    # @param context [Rune::Game::Entity::Context] the context to encode.
    def encode_new_context(context, initial)
      @buffer.encode_bits(context.index, 11) # Write the context's index in the world
      @buffer.encode_bits(initial.position[:current].x - context.position[:current].x, 5) # Write the delta x for the mob
      @buffer.encode_bit(context.state_update?) # Write the context's state update flag bit
      @buffer.encode_bit(context.flags[:region?]) # Write the context's discard_waypoints flag bit
      @buffer.encode_bits(initial.position[:current].y - context.position[:current].y, 5) # Write delta y for the mob
    end

    # Writes the movement of a context to the message
    # @param context [Rune::Game::Entity::Context] the context whose movement to encode.
    def encode_movement(context)
      case context.movement[:type]
      when :TELEPORT
        @buffer.encode_bit(true)
        @buffer.encode_bits(3, 2) # 3 to indicate Placement
        encode_placement(context)
      when :RUN
        @buffer.encode_bit(true)
        @buffer.encode_bits(2, 2) # 2 to indicate Running
        encode_run(context)
      when :WALK
        @buffer.encode_bit(true)
        @buffer.encode_bits(1, 2) # 1 to indicate Walking
        encode_walk(context)
      else
        if context.state_update?
          @buffer.encode_bit(true)
          encode_stand
        else
          @buffer.encode_bit(false)
        end
      end
    end

    # Write the placement of a context placement bits to the message
    # @param context [Rune::Game::Entity::Context] the context whose placement will be written.
    def encode_placement(context)
      @buffer.encode_bit(context.flags[:region?]) # Region change?
      @buffer.encode_bits(context.position[:current].z || 0, 2) # Write the plane. 0 being ground level
      @buffer.encode_bits(context.position[:current].local_y, 7) # Local Y
      @buffer.encode_bits(context.position[:current].local_x, 7) # Local X
      @buffer.encode_bit(context.state_update?) # Update State/Appearance?
      info "Wrote [x: #{context.position[:current].x}, y: #{context.position[:current].y}]"
    end

    # Write the standing movement bits of a context to the message
    def encode_stand
      @buffer.encode_bits(0, 2) # we encode 0 because we're standing
    end

    # Write the walking movement bits of a context to the message
    # @param context [Rune::Game::Entity::Context] the mob whose movement will be written
    def encode_walk(context)
      @buffer.encode_bits(context.movement[:directions][:primary], 3)
      @buffer.encode_bit(context.state_update?) # Update State/Appearance?
    end

    # Write running movement bits of a context to the message
    # @param context [Rune::Game::Entity::Context] the mob whose movement will be written
    def encode_run(context)
      @buffer.encode_bits(context.movement[:directions][:primary], 3)
      @buffer.encode_bits(context.movement[:directions][:secondary], 3)
      @buffer.encode_bit(context.state_update?) # Update State/Appearance?
    end
  end
end


