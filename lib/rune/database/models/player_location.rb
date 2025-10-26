module Rune::Database::Models
  class PlayerLocation < Sequel::Model(Rune::Database.service['database.players'][:player_location])
    set_primary_key :identifier

    def update_location(location)
      update(
        previous_x: x,
        previous_y: y,
        previous_z: z
      )
      update(
        x: location.x,
        y: location.y,
        z: location.z
      )
    end

    # Constructs a <Rune::Game::Map::Position> from the location.
    # @return [Rune::Game::Map::Position]
    def to_position
      Rune::Game::Map::Position.new(x, y, z)
    end
  end
end