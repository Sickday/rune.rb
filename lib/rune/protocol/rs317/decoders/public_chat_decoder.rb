module Rune::Protocol::Decoders
  module PublicChat
    using Rune::Patches::StringRefinements
    using Rune::Patches::IntegerRefinements

    include Rune::Logger::Logging


    # The operation code for the PublicChatPacket
  # @return [Array<Integer>] the operation code for the PublicChatPacket
    OPERATION_CODES = [4].freeze

  # Parses the PublicChatPacket
  # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      effects = @buffer.decode_u8.mutate(:POST_SUB)
      color = @buffer.decode_u8.mutate(:POST_SUB)
      length = @buffer.bytesize
      compressed = @buffer.slice(0, length).ubytes.reverse.collect { _1 + 128}

      decompressed = Rune::Utils::Text.decompress(compressed, length)
      decompressed = Rune::Utils::Text.filter(decompressed)
      decompressed = Rune::Utils::Text.optimize(decompressed)
      recompressed = Rune::Utils::Text.compress(length, decompressed)

      info "(#{context.client.metadata[:ip]}) ChatMessage: #{context.profile.username.capitalize}: #{decompressed}"
      context.chat_message(effects, color, recompressed, decompressed)
    end
  end
end


