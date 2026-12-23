module Rune::Protocol::Decoders
  module ButtonClick
    using Rune::Patches::StringRefinements
    using Rune::Patches::IntegerRefinements

    include Rune::Logger::Logging

    OPERATION_CODES = [185].freeze

  # Parses the ButtonClickPacket
  # @param context [Rune::Game::Entity::Context] the context to decode for
  def decode(context)
    id = @buffer.decode_u16be
    debug "[Button:] User #{context.profile.username.capitalize}, ButtonId #{id}"
    case id
    when 2458 then context.logout(disconnect: true)
    when 3651 then context.client.channel.write_packet({ type: :ClearInterfacesPacket }, context.client)
    else err "Unhandled button! ID: #{id}"
    end
  end
  end
end


