module Rune::Game::Map::Collision
  class Builder
    include Rune::Game::Map::Constants

    # A Builder is used to fill out a Matrix
    # @param maps [Rune::Cache::Map::Index] the map squares.
    # @param locs [Array<Rune::Cache::Definitions::Loc>] the loc definitions.
    def initialize(maps, locs)
      @maps = maps
      @locs = locs
      @matrix = Matrix.new(maps.squares.keys)
    end

    def build
      @maps.squares.each_value { |square| add_square(square) }
      @matrix
    end

    private

    def add_square(square)
      area = Rune::Cache::Map::AreaDecoder.new.decode(@maps.area(square))
      add_area(square, area)

      Rune::Cache::Map::LocDecoder.new(square).decode(@maps.locs(square)).each do |placement|
        plane = placement.plane
        plane -= 1 if area.bridge?(placement.x, placement.y)
        add_loc(placement, plane) unless plane.negative?
      end
    end

    def add_area(square, land)
      base_x = (square.id >> 8) * 64
      base_y = (square.id & 0xFF) * 64

      4.times do |plane|
        64.times do |x|
          64.times do |y|
            @matrix.add(base_x + x, base_y + y, plane, Rune::Game::Map::Collision::Flag::FULL) if land.blocked?(x, y, plane)
          end
        end
      end
    end

    def add_loc(placement, plane)
      loc = @locs[placement.id]
      return unless loc.solid

      case placement.shape
      when 0..3 then add_wall(placement, plane, loc)
      when 9..21 then add_object(placement, plane, loc)
      when 22 then @matrix.add(placement.x, placement.y, plane, Rune::Game::Map::Collision::Flag::FULL) if loc.interactable
      end
    end

    # A straight wall closes 1 side, a corner post 1 corner, and
    # L-shaped wall takes 2 sides.
    def add_wall(placement, plane, loc)
      rotation = placement.rotation

      directions = case placement.shape
                   when 0 then [WNES[rotation]]
                   when 2 then [WNES[rotation], WNES[(rotation + 1) % 4]]
                   else [WNES_DIAGONAL[rotation]]
                   end

      directions.each { |direction| add_side(placement, plane, direction, loc) }
    end

    # Set one side of a tile to CLOSED, and the side of the neighbour that meets it.
    def add_side(placement, plane, direction, loc)
      x = placement.x
      y = placement.y
      opposite = 7 - direction

      @matrix.add(x, y, plane, flags(Rune::Game::Map::Collision::Flag.side(direction), loc))
      @matrix.add(x + X_DELTAS[direction], y + Y_DELTAS[direction], plane, flags(Rune::Game::Map::Collision::Flag.side(opposite), loc))
    end

    # Fills every tile an object covers. A quarter turn swaps its sides.
    def add_object(placement, plane, loc)
      width, length = loc.size.to_a
      width, length = length, width if placement.rotation.odd?

      width.times do |x|
        length.times do |y|
          @matrix.add(placement.x + x, placement.y + y, plane, flags(Rune::Game::Map::Collision::Flag::FULL, loc))
        end
      end
    end

    # Adds the projectile copy of the flags, if the loc stops those too.
    def flags(flags, loc)
      loc.blocks_projectiles ? flags | (flags << Rune::Game::Map::Collision::Flag::PROJECTILES) : flags
    end
  end
end