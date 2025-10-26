module Rune::Protocol::Encoders
  class MembersAndIndex < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements
    # Constructs a MembersAndIndex
    # @param data [Hash] data containing the members value and player index which will be written to the message.
    def initialize(data)
      super('', op_code: 249, type: :FIXED)
      @buffer << data[:members]
                   .encode_u8_add
      @buffer << data[:index]
                   .encode_u16le_add
    end
  end
end


