module Rune::Cache::Map
  class Square
    attr_reader :id, :area, :locs

    def initialize(id, area, locs)
      @id = id
      @area = area
      @locs = locs
    end
  end
end