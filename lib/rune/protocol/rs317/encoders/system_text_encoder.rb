module Rune::Protocol::Encoders
  class SystemText < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new SystemText
    # @param data [Hash] the data for the message.
    def initialize(data)
      super('', op_code: 253, type: :VARIABLE_BYTE)
      @buffer << data[:message]
      @buffer << 10.encode_u8
    end
  end
end


