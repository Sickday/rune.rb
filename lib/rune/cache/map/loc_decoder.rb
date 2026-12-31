module Rune::Cache::Map
  class LocDecoder
    using Rune::Patches::StringRefinements

    Placement = Data.define(:id, :x, :y, :plane, :shape, :rotation)

    def initialize(square)
      @base_x = (square.id >> 8) * 64
      @base_y = (square.id & 0xFF) * 64
    end


    def decode(data)
      placements = []
      id = -1

      while (step = data.decode_smart).positive?
        id += step
        decode_positions(data) { |position, info| placements << place(id, position, info) }
      end

      placements
    end

    private

    def decode_positions(data)
      position = 0

      while (step = data.decode_smart).positive?
        position += step - 1
        yield position, data.decode_u8
      end
    end

    def place(id, position, info)
      Placement.new(
        id:,
        x: @base_x + ((position >> 6) & 0x3F),
        y: @base_y + (position & 0x3F),
        plane: position >> 12,
        shape: info >> 2,
        rotation: info & 0x3
      )
    end
  end
end