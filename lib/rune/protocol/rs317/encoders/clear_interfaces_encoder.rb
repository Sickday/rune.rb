module Rune::Protocol::Encoders
  # The ClearInterfaces class is used to clear all open interfaces.
  class ClearInterfaces < Rune::Network::Packet

    # Constructs a ClearInterfaces
    def initialize
      super('', op_code: 219, type: :FIXED)
    end
  end
end


