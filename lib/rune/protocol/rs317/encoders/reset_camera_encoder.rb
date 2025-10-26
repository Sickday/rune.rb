module Rune::Protocol::Encoders
  class ResetCamera < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new CenterRegion
    def initialize(_)
      super('', op_code: 107, type: :FIXED)
    end
  end
end
