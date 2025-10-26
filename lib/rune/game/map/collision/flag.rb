module Rune::Game::Map::Collision
  class Flag

    def initialize(bit)
      @bit = bit
    end

    def as_short
      (1 << @bit) & 0xFFFF
    end

    class << self
      MOB_NORTH_WEST = 1
      MOB_NORTH = 2
      MOB_NORTH_EAST = 3
      MOB_EAST = 4
      MOB_SOUTH_EAST = 5
      MOB_SOUTH = 6
      MOB_SOUTH_WEST = 7
      MOB_WEST = 8
      PROJECTILE_NORTH_WEST = 9
      PROJECTILE_NORTH = 10
      PROJECTILE_NORTH_EAST = 11
      PROJECTILE_EAST = 12
      PROJECTILE_SOUTH_EAST = 13
      PROJECTILE_SOUTH = 14
      PROJECTILE_SOUTH_WEST = 15
      PROJECTILE_WEST = 16


      def for_type(type)
        type == :PROJECTILE ? projectiles : mobs
      end

      def mobs
        [
          MOB_NORTH_WEST,
          MOB_NORTH,
          MOB_NORTH_EAST,
          MOB_WEST,
          MOB_EAST,
          MOB_SOUTH_WEST,
          MOB_SOUTH,
          MOB_SOUTH_EAST
        ].freeze
      end

      def projectiles
        [
          PROJECTILE_NORTH_WEST,
          PROJECTILE_NORTH,
          PROJECTILE_NORTH_EAST,
          PROJECTILE_WEST,
          PROJECTILE_EAST,
          PROJECTILE_SOUTH_WEST,
          PROJECTILE_SOUTH,
          PROJECTILE_SOUTH_EAST
        ].freeze
      end
    end
  end
end