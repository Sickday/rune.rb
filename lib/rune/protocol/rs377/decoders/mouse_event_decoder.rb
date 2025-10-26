module Rune::Protocol::Decoders
  module MouseEvent
    using Rune::Patches::StringRefinements

    OPERATION_CODES = [171].freeze
    # A mouse movement event
    Movement = Struct.new(:clicks, :x, :y, :delta?) do

      def inspect
        log! Rune::LOGGER[:colors].blue("[CLICK_COUNT:] #{self.clicks} [DELTA:] #{self.delta?}  #{Rune::LOGGER[:colors].cyan.bold("[X:] #{self.x}")} #{Rune::LOGGER[:colors].blue.bold("[Y:] #{self.y}")}")
      end
    end

    # Parses the MouseEvent
    def decode(_)
      if length == 2
        data = @buffer.decode_u16be
        return Movement.new(data >> 12, data >> 6 & 0x3f, data & 0x3f, true)
      elsif length == 3
        data = @payload.read_medium & ~0x800000
      else
        data = @payload.read_int & ~0xc0000000
      end
      Movement.new(data >> 19, (data & 0x7f) % 765, (data & 0x7f) / 765, false).inspect
    end
  end
end


