module Rune::Network::RS377
  class ClearInterfaces < Rune::Network::Packet

    # Constructs a ClearInterfaces
    def initialize
      super('', op_code: 29, type: :FIXED)
    end
  end
end


