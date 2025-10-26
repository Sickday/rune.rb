module Rune::Protocol::Decoders
  module Command
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    # The Operation Codes for this packet.
    # @return [Array<Integer>] the operation codes for this packet.
    OPERATION_CODES = [103].freeze

  # Parses the CommandPacket
  # @param context [Rune::Game::Entity::Context] the context to decode for
  def decode(context)
    command_string = decode(type: :string).split(' ')
    label = command_string.shift

    log "Parsing command: #{label}"
    command = context.fetch_command(label&.capitalize&.to_sym)
    if command
      command.new({ context: context, world: context.world, message: self, command: command_string })
    else
      context.client.channel.write_packets([].tap do |bundle|
        bundle << { type: :SystemTextPacket, data: { message: "Could not decode Command: #{label.capitalize}" } }
      end)
    end
  end
  end
end



