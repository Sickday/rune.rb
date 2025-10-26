module Rune::Protocol::Decoders
  module MouseEvent
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

  # The Operation Codes for this packet.
  # @return [Array<Integer>] the operation codes for this packet.
  OPERATION_CODES = [241].freeze

  # A mouse movement event
  Movement = Struct.new(:clicks, :x, :y, :delta?) do
    def inspect
      Rune.global_logger.info "[CLICK_COUNT:] #{self.clicks} [#{self.delta? ? 'ΔX:' : 'X:' }#{self.x}][#{self.delta? ? 'ΔY:' : 'Y:' }#{self.y}]"
    end
  end

  # Parses the MouseEventPacket
  def decode(_)
    if length == 2
      data = @buffer.decode_u16be
      return Movement.new(data >> 12, data >> 6 & 0x3f, data & 0x3f, true)
    elsif length == 3
      data = @buffer.decode_u24be & ~0x800000
    else
      data = @buffer.decode_u32be & ~0xc0000000
    end
    Movement.new(data >> 19, (data & 0x7f) % 765, (data & 0x7f) / 765).inspect
  end
  end
end


