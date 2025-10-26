module Rune::Protocol::Decoders
  module Mystery
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    OPERATION_CODES = [78].freeze

    # Parses the WindowFocus
    def decode(_)
      value = @buffer.decode_u32be
      info "[Mystery=#{value == 0x3f008edd? 'Valid' : 'Invalid'}]"
    end
  end
end