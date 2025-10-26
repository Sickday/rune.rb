module Rune::Protocol::Decoders
  module ArrowKey
    include Rune::Logger::Logging

    using Rune::Patches::StringRefinements

    OPERATION_CODES = [140].freeze

    # A arrow rotation event
    # @param yaw [Integer] the yaw of the rotation
    # @param roll [Integer] the roll of the rotation.
    Rotation = Struct.new(:roll, :yaw) do
      include Rune::Logger::Logging

      def inspect
        log! "Camera Rotation: [Roll=#{self.roll},Yaw=#{self.yaw}]"
      end
    end

    # Parses the ArrowKey
    def decode(_)
      Rotation.new(@buffer.decode_u16le, @buffer.decode_u16le).inspect
    end
  end
end



