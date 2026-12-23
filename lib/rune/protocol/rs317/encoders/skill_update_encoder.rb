module Rune::Protocol::Encoders
  class SkillUpdate < Rune::Network::Packet
    using Rune::Patches::IntegerRefinements

    # Constructs a new StatUpdate
    # @param data [Hash] data containing the skill ID, experience and level to write to the message.
    def initialize(data)
      super('', op_code: 134, type: :FIXED)
      @buffer << data[:id]
                   .encode_i8
      @buffer << data[:experience]
                   .to_i
                   .encode_u32me
      @buffer << data[:level]
                   .encode_u8
    end
  end
end


