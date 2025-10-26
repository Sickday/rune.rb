module Rune::Game::Entity
  # Models a mobile model.
  class Mob
    include Rune::Core::Identifiable
    include Rune::Game::Entity::Helpers::Movement
    include Rune::Game::Entity::Helpers::Flags

    # @return [Object] a definition object contains details about the Mobs properties. TODO: impl mob definitions.
    attr :definition

    # @return [Rune::Game::Entity::Animation] the current Animation of the Mob
    attr :animation

    # @return [Rune::Game::Entity::Graphic] the current Graphic of the Mob
    attr :graphic

    # @return [Rune::Game::Entity::Message] the current Message of the Mob
    attr :message

    # @return [Rune::Game::Map::Regional] the regional position for the mob
    attr :regional

    # @return [Integer] the index of the Mob within it's world Instance's mob list.
    attr_accessor :index

    # Constructs a new Mob object with the passed definition.
    # @param definition [Object] the Definition for the mob.
    def initialize(definition)
      load_definition(definition)
      load_movement
    end

    def sync
      move
    end

    private

    # Initializes certain mob variables from it's definition.
    def load_definition(definition)
      @identifier = definition.id
      @definition = definition
    end
  end
end


