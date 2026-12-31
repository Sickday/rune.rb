module Rune::Game::Entity

  # A Mob that is representing the context of a connected {Client}.
  class Context < Rune::Game::Entity::Mob
    include Rune::Logger::Logging
    include Rune::Core::Identifiable

    include Rune::Game::Entity::Helpers::State
    include Rune::Game::Entity::Helpers::Looks
    include Rune::Game::Entity::Helpers::Chat
    include Rune::Game::Entity::Helpers::Command

    # @!attribute [r] session
    # @return [Rune::Network::Client] the {Client} for the {Context}.
    attr_reader :client

    # @!attribute [r] profile
    # @return [Rune::Database::PlayerProfile] the {PlayerProfile} of the {Context} which acts as it's definition.
    attr_reader :profile

    # @!attribute [r] world
    # @return [Rune::Game::World::Instance] the world Instance the {Context} is registered to.
    attr_reader :world

    # @!attribute [r] equipment
    # @return [Hash] the Equipment.
    attr_reader :equipment

    # @!attribute [r] inventory
    # @return [Rune::Game::ItemContainer] the Inventory database for the Context
    attr_reader :inventory

    attr_reader :locals

    attr_reader :visible
    # Constructs a new Context entity.
    # @param session [Rune::Network::Client] the session to be associated with the entity.
    # @param profile [Rune::Database::PlayerProfile] the profile that will act as the definition for the context mob.
    def initialize(client, profile)
      @client = client
      @profile = profile
      @locals = @visible = Set.new
      super(profile)
    end

    def load_state
      @attributes = @profile.attributes
      super
    end

    # Performs a series of tasks associated with deserializing and saving player information to relevant datastores.
    def logout(disconnect: false)

      # Dump the inventory database
      @profile.items.save_inventory(@inventory[:container].data)

      # Dump the equipment database
      @profile.items.save_equipment(@equipment)

      # Set the position.
      @profile.location.update_location(@position[:current])

      # Detach from the world.
      @world.release(self)

      # Post the client
      #@profile.attributes.post_session(@client.ip)

      # Write the actual logout.
      @client.disconnect(reason: :logout) if disconnect
    end

    # Performs a series of task related with constructing and initializing a context's data and attaching the context to the <@world> instance.
    # @param world [Rune::Game::World::Instance] the world instance the context is attached to.
    def login(first_login = false)
      load_state
      load_looks
      load_commands
      load_chat
      load_skills
      update(:region)

      @inventory = @profile.items.load_inventory(initial: first_login)
      @equipment = @profile.items.load_equipment(initial: first_login)
      @name_hash = Rune::Utils::Name.to_hash(@client.metadata[:session][:username])
    rescue StandardError => e
      error "An error occurred while logging in: #{e.message}"
      error e.backtrace&.join("\n")
    end

    # Effectively attaches this context to a world instance.
    # @param world [Rune::Game::World::Instance] the game world instance.
    # @param index [Integer] the index of the player.
    def attach_to(world, index)
      @index = index
      @world = world

      @client.send_data([Rune::Network::LOGIN_RESPONSES[:SUCCESS], @profile.attributes.rights, 0].pack('CCC'))
      @client.use_context(self)

      # Members and Index
      @client.write([{ type: :MembersAndIndex,
                       data: { members: @profile.status.membership, index: @index } },
                     { type: :SystemText,
                       data: { message: "Welcome to RuneScape." } }])

      # Sidebars
      @client.write([].tap do |bundle|
        Rune::Protocol.service['protocol.sidebar_interfaces'].each do |tab|
          bundle << { type: :DisplaySidebar,
                      data: { tab_id: Rune::Protocol.service['protocol.sidebar_interfaces'].index(tab),
                              interface_id: tab } }
        end
      end)
    end

    # @return [String] an inspection of the Context
    def inspect
      str = super
      str << "[INVENTORY]: #{@inventory.inspect}"
      str << "[POSITION]: #{@position.inspect}"
    end

    def prepare
      if @client.closed?
        logout(disconnect: false)
        return
      end

      looks.generate(@appearance, @equipment, @name_hash, self) if looks_update?
      state.generate(@flags, self) if state_update?
    end

    # Dispatches a {ContextSynchronizationPacket} to the <@client>. If a region change is needed, a {CenterRegionPacket} is written before the {ContextSynchronizationPacket}.
    def sync(herd)
      update_chat
      move

      @client.channel.write_packets([].tap do |bundle|
        bundle << { type: :LoadCenterRegion, data: @regional } if @flags[:region?]
        bundle << { type: :ContextSynchronization, data: { context: self } }
        # bundle << { type: :ResetCamera, data: self }
      end)
    end

    def finish
      reset_flags
      reset_movement
    end

    # Mutual comparison
    # @param other_context [Rune::Game::Entity::Context] the other context.
    def <=>(other_context)
      @index <=> other_context.index
    end

    def unequip(slot)
      @equipment[slot] = nil
    end

    private

    # Initializes Stats for the Context.
    def load_skills
      @stats = @profile.skills
      update(:stats)
    end
  end
end


