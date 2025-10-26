module Rune::Protocol::Encoders

  class SystemText < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new SystemText
    # @param message_contents [String] the contents of the message.
    def initialize(data)
      super('', op_code: 63, type: :VARIABLE_BYTE)
      @buffer << data[:message]
      @buffer << 10.encode_u8
    end
  end
end


