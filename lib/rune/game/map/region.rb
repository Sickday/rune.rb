module Rune::Game::Map
  class Region
    # @return [Rune::Game::Map::Regional] regional coordinates of the region
    attr_reader :coordinates

    def initialize(x, y)
      @coordinates = Rune::Game::Map::Regional.new(x, y)
      @entities = {}
    end

    def register_entity(entity, notify)
      return unless valid_position?(entity.position)

      @entities[entity.class] << entity
      entity.state.update_region(self) if notify
    end

    # Checks if the given position is within the region.
    # @param [Rune::Game::Map::Position] position
    # @return [Boolean] true if the position is within the region, false otherwise
    def valid_position?(position)
      @coordinates.eql?(Regional.from_position(position))
    end
  end
end