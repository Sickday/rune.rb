module Rune::Protocol::Decoders
  module ContextDesign
    using Rune::Patches::StringRefinements


    # The Operation Codes for this packet.
    # @return [Array<Integer>] the operation codes for this packet.
    OPERATION_CODES = [100].freeze

  # Parses the ContextDesignPacket
  # @param context [Rune::Game::Entity::Context] the context to decode for
  def decode(context)
    context.appearance.update(gender: read_byte, head: read_byte, beard: read_byte,
                              chest: read_byte, arms: read_byte, hands: read_byte,
                              legs: read_byte, feet: read_byte, hair_color: read_byte,
                              torso_color: read_byte, leg_color: read_byte, feet_color: read_byte,
                              skin_color: read_byte)
    context.update(:state)
  end
  end
end



