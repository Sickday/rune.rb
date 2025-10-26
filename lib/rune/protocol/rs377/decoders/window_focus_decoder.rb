module Rune::Protocol::Decoders
  module WindowFocus
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    OPERATION_CODES = [187].freeze

    # Parses the WindowFocus
    def decode(_)
      focused = @buffer.decode_u8
      info "[ClientFocus=#{focused.positive? ? 'Focused' : 'Unfocused'}]"
    end
  end
end


