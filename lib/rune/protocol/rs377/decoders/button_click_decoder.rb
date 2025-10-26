module Rune::Protocol::Decoders
  module ButtonClick
    include Rune::Logger::Logging

    using Rune::Patches::StringRefinements

    OPERATION_CODES = [79].freeze

    # Parses the ButtonClick
    # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      id = @buffer.decode_u16be
      case id
      when 2458 then context.logout
      when 3651 then context.session.write_message(:ClearInterfaces)
      else error "Unhandled button! ID: #{id}"
      end
    end
  end
end


