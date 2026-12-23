module Rune::Protocol::Encoders
  class LoadCenterRegion < Rune::Network::Packet
    include Rune::Logger::Logging

    using Rune::Patches::IntegerRefinements

    # Constructs a new LoadCenterRegion Packet
    # @param regional [Rune::Game::Map::Regional] regional data containing x and y coordinates to write to the message.
    def initialize(regional)
      super('', op_code: 73, type: :FIXED)
      @buffer << (regional.x + 6)
                   .encode_u16be_add
      @buffer << (regional.y + 6)
                   .encode_u16be
    end
  end
end


