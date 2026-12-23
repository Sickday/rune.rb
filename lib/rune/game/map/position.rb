module Rune::Game::Map
  # A Position object provides a base tile as well as region and local tiles.
  class Position
    attr_reader :packed

    # Called when a new Position is created.
    # @param abs_x [Integer] the x coordinate.
    # @param abs_y [Integer] the y coordinate.
    # @param z [Integer] the z coordinate.
    def initialize(abs_x, abs_y, z = 0)
      raise "Height cannot be greater than 0-#{Rune::Game::Map::POSITION_HEIGHT_LEVELS}!" unless z <= Rune::Game::Map::POSITION_HEIGHT_LEVELS

      @packed = z << 30 | (abs_y & 0x7FFF) << 15 | abs_x & 0x7FFF
    end

    # Compares this position to another
    # @param other [Position] the other Position
    def eql?(other)
      return false unless other.is_a? Position

      @packed == other.packed
    end

    # Get the x coordinate of the Position.
    # @return [Integer] the x coordinate of the Position.
    def x; packed & 0x7FFF; end

    # Get the y coordinate of the Position.
    # @return [Integer] the y coordinate of the Position.
    def y; (packed >> 15) & 0x7FFF; end

    # Get the z coordinate of the Position.
    def z; packed >> 30; end

    # Get the x coordinate of the central Region
    # @return [Integer] the x coordinate of the central Region.
    def central_region_x; x / 8; end

    # Get the y coordinate of the central Region
    # @return [Integer] the y coordinate of the central Region.
    def central_region_y; y / 8; end

    # Get the local x coordinate inside the region of `base` Position.
    # @param base [Position] the base position.
    # @return [Integer] the local x coordinate for the region of `base`.
    def local_x(base = self); x - base.top_left_region_x * 8; end

    # Get the local y coordinate inside the region of `base` Position.
    # @param base [Position] the base position.
    # @return [Integer] the local y coordinate for the region of `base`.
    def local_y(base = self); y - base.top_left_region_y * 8; end

    # Calculates the distance between this Position and another Position.
    # @param other [Position] the other Position
    # @return [Integer] the distance between the two positions.
    def distance_between(other)
      delta_x = x - other.x
      delta_y = y - other.y
      Math. Math.sqrt(delta_x * (delta_x + delta_y) * delta_y).ceil
    end

    # The longest horizontal or vertical delta between this position and another..
    # @return [Integer] the longest horizontal or vertical delta between the position.
    # @param other [Position] the other position
    def longest_delta(other)
      delta_x = (x - other.x).abs
      delta_y = (y - other.y).abs
      [delta_x, delta_y].max
    end

    # The X coordinate of the region this position is in.
    # @return [Integer] The X coordinate of the region this position is in.
    def top_left_region_x; x / 8 - 6; end

    # The Y coordinate the region this position is in.
    # @return [Integer] The Y coordinate of the region this position is in.
    def top_left_region_y; y / 8 - 6; end

    # Gets regional coordinates for a Position
    # @param position [Position] the Position to get regional coordinates for.
    def regional(position = self)
      Regional.from_position(position)
    end

    # Checks if `other` is within view of this Position
    # @param other [Position] the position that may or may not be in view
    # @return [Boolean] is the distance between the Position and other greater less than 16
    def within_view?(other, distance)
      delta_x = (x - other.x).abs
      delta_y = (y - other.y).abs
      delta_x <= distance && delta_y <= distance && z == other.z
    end

    # Create a new Position based off this position but `count` steps in `direction`.
    # @param count [Integer] the number of steps to make.
    # @param direction [Direction] the direction to make steps in.
    # @return [Position] A new Position that is `count` steps in `direction` ahead of this one.
    def step(count, direction)
      Position.new(
        x + (count * direction.delta_x),
        y + (count * direction.delta_y),
        z
      )
    end

    def inspect
      "[AbsX: #{x}, AbsY: #{y}, AbsZ: #{z}] || [LocX: #{local_x}, LocY: #{local_y}] || [RegX: #{top_left_region_x}, RegY: #{top_left_region_y}]"
    end
  end
end

