module Rune::Protocol::Encoders
  # The DisplaySidebar class is used to display a sidebar tab in the client.
  class DisplaySidebar < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new DisplaySidebar object.
    # @param data [Hash] data containing the form id and menu ID
    def initialize(data)
      super('', op_code: 71, type: :FIXED)
      @buffer << data[:interface_id].encode_u16be
      @buffer << data[:tab_id]
                   .encode_u8_add
    end
  end
end


