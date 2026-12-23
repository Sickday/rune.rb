module Rune::Protocol::Encoders
  # The DisplayInterface class is used to display an interface in a client.
  class DisplayInterface < Rune::Network::Packet
    using Rune::Patches::StringRefinements

    # Constructs a DisplayInterface
    # @param id [Integer] the id of the interface
    def initialize(id)
      super('', op_code: 97, type: :FIXED)
      @buffer << id.encode_u16be
    end
  end
end


