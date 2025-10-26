module Rune::Protocol::Decoders
  module PublicChat
    include Rune::Logger::Logging

    using Rune::Patches::StringRefinements
    using Rune::Patches::IntegerRefinements

    OPERATION_CODES = [49].freeze

    # Parses the PublicChat
    # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      color = @buffer.decode_u8.mutate(:NEG)
      effects = @buffer.decode_u8.mutate(:ADD)
      length = @buffer.bytesize
      compressed = @buffer.slice(0, length).ubytes

      decompressed = Rune::Utils::Text.decompress(compressed, length)
      decompressed = Rune::Utils::Text.filter(decompressed)
      decompressed = Rune::Utils::Text.optimize(decompressed)
      recompressed = Rune::Utils::Text.compress(length, decompressed)

      info "(#{context.signature}) ChatMessage: #{decompressed}"
      context.chat_message(effects, color, recompressed, decompressed)
    end
  end
end



