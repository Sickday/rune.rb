module Rune::Protocol::Encoders
  class DisplayInterface < Rune::Network::Packet

    # Constructs a DisplayInterface
    # @param id [Integer] the ID of the interface to display
    def initialize(id)
      super('', op_code: 159, type: :FIXED)
      encode(id, type: :short, mutation: :ADD, order: :LITTLE)
    end
  end
end


