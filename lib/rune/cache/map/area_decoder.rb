module Rune::Cache::Map
  class AreaDecoder
    TILES = 4 * 64 * 64

    def decode(data)
      bytes = data.bytes
      Area.new(Array.new(TILES) { decode_tile(bytes) })
    end

    private

    # Only the flags are kept. The rest is how the tile looks.
    def decode_tile(bytes)
      flags = 0

      until bytes.empty?
        case opcode =  bytes.shift
        when 0 then return flags
        when 1
          bytes.shift
          return flags
        when 2..49 then bytes.shift
        when 50..81 then flags = opcode - 49
        end
      end
    end
  end
end