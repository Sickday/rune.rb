module Rune::Protocol::Decoders
  module ContextDesign
    OPERATION_CODES = [163].freeze

  # Parses the ContextDesign
  # @param context [Rune::Game::Entity::Context] the context to decode for
  def decode(context)
    context.appearance.update(gender: @payload.read_byte, head: @payload.read_byte, beard: @payload.read_byte,
                              chest: @payload.read_byte, arms: @payload.read_byte, hands: @payload.read_byte,
                              legs: @payload.read_byte, feet: @payload.read_byte, hair_color: @payload.read_byte,
                              torso_color: @payload.read_byte, leg_color: @payload.read_byte, feet_color: @payload.read_byte,
                              skin_color: @payload.read_byte)
    context.update(:state)
  end
  end
end


