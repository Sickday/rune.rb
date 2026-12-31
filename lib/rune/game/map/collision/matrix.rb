module Rune::Game::Map::Collision
  class Matrix
    include Rune::Game::Map::Constants

    # The sides of the tile being entered that stop a step in each direction.
    ENTERED_FROM = {
      NORTH_WEST => [SOUTH, SOUTH_EAST, EAST],
      NORTH => [SOUTH],
      NORTH_EAST => [SOUTH, SOUTH_WEST, WEST],
      WEST => [EAST],
      EAST => [WEST],
      SOUTH_WEST => [NORTH, NORTH_EAST, EAST],
      SOUTH => [NORTH],
      SOUTH_EAST => [NORTH, NORTH_WEST, WEST]
    }.transform_values { |sides| sides.sum { Rune::Game::Map::Collision::Flag.side(_1) } | Rune::Game::Map::Collision::Flag::FULL }.freeze

    # @param square_ids [Array<Integer>] the map squares that exist.
    def initialize(square_ids)
      @squares = square_ids.to_h { |id| [id, []] }
    end

    def add(x, y, plane, flags)
      tiles = tiles_for(x, y, plane)
      tiles[index(x, y)] |= flags if tiles
    end

    def remove(x, y, plane, flags)
      tiles = tiles_for(x, y, plane)
      tiles[index(x, y)] &= ~flags if tiles
    end

    # The flags of a tile.
    def value(x, y, plane)
      square = @squares[square_id(x, y)]
      return Flag::CLOSED if square.nil?

      tiles = square[plane]
      tiles ? tiles[index(x, y)] : 0
    end

    # Whether one step can be taken from a tile. A diagonal one also needs
    # both of the tiles it cuts between.
    def step?(x, y, plane, direction, projectile: false)
      delta_x = X_DELTAS[direction]
      delta_y = Y_DELTAS[direction]
      return false unless enter?(x + delta_x, y + delta_y, plane, direction, projectile)
      return true if delta_x.zero? || delta_y.zero?

      enter?(x + delta_x, y, plane, delta_x.positive? ? EAST : WEST, projectile) &&
        enter?(x, y + delta_y, plane, delta_y.positive? ? NORTH : SOUTH, projectile)
    end

    private

    def enter?(x, y, plane, direction, projectile)
      flags = value(x, y, plane)
      flags >>= Rune::Game::Map::Collision::Flag::PROJECTILES if projectile
      flags.nobits?(ENTERED_FROM[direction])
    end

    # A plane's tiles, made when something is first put on it.
    def tiles_for(x, y, plane)
      square = @squares[square_id(x, y)]
      square && (square[plane] ||= Array.new(64 * 64, 0))
    end

    def square_id(x, y) = ((x >> 6) << 8) | (y >> 6)

    def index(x, y) = ((x & 0x3F) << 6) | (y & 0x3F)
  end
end