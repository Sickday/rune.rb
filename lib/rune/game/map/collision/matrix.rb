module Rune::Game::Map::Collision
  class Matrix
    include Rune::Game::Map::Collision::Constants

    # Create a new Collision Matrix
    # @param width [Integer] the width of the matrix
    # @param length [Integer] the length of the matrix
    def initialize(width, length)
      @length = length
      @width = width
      @matrix = Array.new(width * length, 0)
    end

    def all?(x, y, flags)
      flags.each do |flag|
        return false if flagged?(x, y, flag)
      end

      true
    end

    # Get the index in the matrix for the given x and y
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @return [Integer] the index
    def index_of(x, y); y * @width + x; end

    # Clears the value of the specified flag for the coordinate pair.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @param flag [Rune::Game::Map::Collision::Flag] the collision flag
    def clear(x, y, flag); set_index_value(x, y, (@matrix[index_of(x, y)] & ~flag.as_short) & 0xFFFF); end

    # Checks whether the specified CollisionFlag is set for the specified coordinate pair.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @param flag [Rune::Game::Map::Collision::Flag] the collision flag
    # @return [Boolean] whether the flag is set
    def flagged?(x, y, flag); (@matrix[index_of(x, y)] & flag.as_short) == 0; end

    # Adds a flag for the specified coordinate pair.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @param flag [Rune::Game::Map::Collision::Flag] the collision flag
    def flag(x, y, flag); @matrix[index_of(x, y)] |= flag.as_short; end

    # Block the tile while optionally allowing projectiles
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @param projectiles [Boolean] should projectiles be allowed?
    def block(x, y, projectiles)
      set_index_value(x, y, projectiles ? ALL_BLOCKED : ALL_MOBS_BLOCKED)
    end

    # Block the tile at the specified coordinates.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    def block_all(x, y); block(x, y, true); end


    # Get the value of the specified tile.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @return [Integer] the value of the tile
    def value(x, y); @matrix[index_of(x, y)] & 0xFFFF; end

    # Resets the cell of the specified coordinates
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    def reset(x, y); set_index_value(x, y, ALL_ALLOWED); end

    # Reset all cells in the matrix.
    def reset_all
      @width.times do |x|
        @width.times do |y|
          reset(x, y)
        end
      end
    end

    # Set the index value to a flag for the specified coordinates.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @param flag [Rune::Game::Map::Collision::Flag] the flag to set
    def set_index_flag(x, y, flag); set_index_value(x, y, flag.as_short); end

    # Set the index value for the specified coordinates.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @param value [Integer] the value to set
    def set_index_value(x, y, value); @matrix[index_of(x, y)] = value; end

    # Determines whether an Entity of the specified type can traverse the tile at the specified coordinates.
    # @param x [Integer] the x coordinate
    # @param y [Integer] the y coordinate
    # @param entity_type [Symbol] the type of entity
    # @param direction [Symbol] the direction the entity is approaching from
    # @return [Boolean] true if the tile at the specified coordinates is not traversable by the entity type
    def untraversable?(x, y, entity_type, direction)
      flags = Flag.for_type(entity_type)
      northwest = 0
      north = 1
      northeast = 2
      west = 3
      east = 4
      southwest = 5
      south = 6
      southeast = 7

      case direction
      when :NORTH_WEST
        return flagged?(x, y, flags[southeast]) || flagged?(x, y, flags[south]) || flagged?(x, y, flags[east])
      when :NORTH
        return flagged?(x, y, flags[south])
      when :NORTH_EAST
        return flagged?(x, y, flags[southwest]) || flagged?(x, y, flags[south]) || flagged?(x, y, flags[west])
      when :EAST
        return flagged?(x, y, flags[west])
      when :SOUTH_EAST
        return flagged?(x, y, flags[northwest]) || flagged?(x, y, flags[north]) || flagged?(x, y, flags[west])
      when :SOUTH
        return flagged?(x, y, flags[north])
      when :SOUTH_WEST
        return flagged?(x, y, flags[northeast]) || flagged?(x, y, flags[north]) || flagged?(x, y, flags[east])
      when :WEST
        return flagged?(x, y, flags[east])
      else raise "Unrecognized direction: #{direction}"
      end
    end

    def self.create_matricies(count, width, length)
      count.times.reduce([]) { _1 << Matrix.new(width, length) }
    end
  end
end