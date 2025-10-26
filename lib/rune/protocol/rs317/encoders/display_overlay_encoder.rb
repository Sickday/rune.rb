module Rune::Protocol::Encoders
  # The DisplayOverlay class is used for sending overlay display packets to the client.
  class DisplayOverlay < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a DisplayOverlay
    # @param id [Integer] the ID of the overlay
    def initialize(id)
      super('', op_code: 208, type: :FIXED)
      @buffer << id.encode_u16le
    end
  end
end


