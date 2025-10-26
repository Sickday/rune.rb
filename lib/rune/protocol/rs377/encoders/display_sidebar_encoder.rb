module Rune::Protocol::Encoders

  class DisplaySidebar < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new DisplaySidebar object.
    # @param data [Hash] data containing the form id and menu ID
    def initialize(data)
      super('', op_code: 10, type: :FIXED)
      @buffer << data[:tab_id]
                   .encode_u8_sub
      @buffer << data[:interface_id]
                  .encode_u16be_add
    end
  end
end


