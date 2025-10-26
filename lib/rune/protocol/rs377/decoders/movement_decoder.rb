module Rune::Protocol::Decoders
  module Movement

    OPERATION_CODES = [28, 213, 247].freeze
    # Parses the Movement
    # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      context.parse_movement(self)
    end
  end
end



