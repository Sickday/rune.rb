module Rune::Cache::Map
  class Area
    BLOCKED = 0x1
    BRIDGE = 0x2

    def initialize(flags)
      @flags = flags.freeze
    end

    def blocked?(x, y, plane)
      plane += 1 if bridge?(x, y)
      plane < 4 && flags(x, y, plane).anybits?(BLOCKED)
    end

    def bridge?(x, y) = flags(x, y, 1).anybits?(BRIDGE)

    private

    def flags(x, y, plane) = @flags[(plane << 12) | ((x & 0x3F) << 6) | (y & 0x3F)]
  end
end