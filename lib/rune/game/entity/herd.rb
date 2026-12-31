module Rune::Game::Entity
  class Herd
    include Rune::Game::Map::Constants

    CELL_SIZE = 16

    def initialize(entities)
      @cells = entities.group_by { |entity| cell_of(entity.position.current) }
    end

    # Everyone in view of a position.
    def around(position)
      cell_x, cell_y, plane = cell_of(position)

      [-1, 0, 1].product([-1, 0, 1]).flat_map do |x, y|
        @cells.fetch([cell_x + x, cell_y + y, plane], []).select do |entity|
          entity.position.current.within_view?(position, VIEWABLE_DISTANCE)
        end
      end
    end

    private

    def cell_of(position) = [position.x / CELL_SIZE, position.y / CELL_SIZE, position.z]
  end
end