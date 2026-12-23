module Rune::Protocol::Decoders
  module MouseClick
    using Rune::Patches::StringRefinements


    # The Operation Codes for this packet.
    # @return [Array<Integer>] the operation codes for this packet.
    OPERATION_CODES = [240].freeze

  # Parses the MouseClickPacket
  def decode(context)
    data = @buffer.decode_u32be
    coordinates = data & 0x3FFFF
    log! "[Click:] User: #{context.profile.username.capitalize}, Right?: #{(data >> 19 & 0x1) == 1} Delay: #{(data >> 20) * 50}, [x: #{coordinates & 765}, y: #{coordinates / 765}]"
  end
  end
end


