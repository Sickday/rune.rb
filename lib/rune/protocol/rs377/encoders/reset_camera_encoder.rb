module Rune::Protocol::Encoders
  class ResetCamera < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new ResetCamera packet.
    def initialize(_)
      super('', op_code: 148, type: :FIXED)
    end
  end
end
