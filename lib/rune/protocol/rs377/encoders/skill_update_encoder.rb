module Rune::Protocol::Encoders
  class SkillUpdate < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new StatUpdatePacket
    # @param data [Hash] data containing the skill ID, experience and level to write to the message.
    def initialize(data)
      super('', op_code: 49, type: :FIXED)
      @buffer << data[:id]
                  .mutate(:NEG)
                  .encode_i8
      @buffer << data[:level]
                  .encode_u8
      @buffer << data[:experience]
                   .to_i
                   .encode_u32be
    end
  end
end


