module Rune::Protocol::Encoders
  class DisplayOverlay < Rune::Network::Packet

    # Constructs a DisplayOverlay
    # @param id [Integer] the ID of the corresponding Overlay.
    def initialize(id)
      super('', op_code: 50, type: :FIXED)
      encode(id, type: :short)
    end
  end
end


