module Rune::Protocol::Encoders
  class CenterRegion < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new CenterRegionPacket
    # @param regional [Rune::Game::Map::Regional] regional data containing x and y coordinates to write to the message.
    def initialize(regional)
      super('', op_code: 222, type: :FIXED)
      @buffer << (regional.y + 6).encode_u16be
      @buffer << (regional.x + 6).encode_u16le_add
    end
  end
end


