module Rune::Game::Map
  # An object holding the top left X and Y coordinates of a {Region}
  class Regional

    # The x and y coordinates for the regional. (comparable to Position#top_left_region_x, or Position#top_left_region_y)
    attr_reader :x

    attr_reader :y

    # Called when a new Regional is created
    # @param regional_x [Integer] the regional_x coordinate
    # @param regional_y [Integer] the regional_y coordinate
    def initialize(x, y)
      @x = x
      @y = y
    end

    # Checks if the Regional holds the same value as another
    # @param other [Regional] the Regional to compare with.
    # @return [Boolean] whether the two Regions are equal.
    def eql?(other)
      return false unless other.is_a? Regional

      @x == other.x && @y == other.y
    end

    def absolute_x
      Rune::Game::Map::REGION_SIZE * (@x + 6)
    end

    def absolute_y
      Rune::Game::Map::REGION_SIZE * (@y + 6)
    end


    def hash; x << 16 | y; end

    # Checks if the Regional would include the given Position
    # @param position [Rune::Game::Map::Position] the Position.
    def includes?(position)
      Regional.from_position(position).eql?(self)
    end

    def inspect
      "CENTRAL: [CentralX:#{@coordinates[:x]}, CentralY:#{@coordinates[:y]}] || ABSOLUTE: [AbsoluteX:#{absolute_x}, AbsoluteY:#{absolute_y}]"
    end

    class << self
      # @param other [Position] the Position to get the regional for
      # @return [Regional] regional Position for the given Position
      def from_position(other); Regional.new(other.top_left_region_x, other.top_left_region_y); end
    end
  end
end


