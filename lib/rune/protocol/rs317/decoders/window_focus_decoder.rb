module Rune::Protocol::Decoders
  module WindowFocus
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    # The {WindowFocusPacket} operation code.
    # @return [Array<Integer>] the {WindowFocusPacket} operation code.
    OPERATION_CODES = [3].freeze

  # Parses the WindowFocusPacket
  def decode(ctx)
    focused = @buffer.decode_u8.positive?
    info "(#{ctx.client.metadata[:ip]}) Client Focus: #{focused ? '[Focused]' : '[Unfocused]'}!"
  end
  end
end


