module Rune::Protocol::Decoders
  module ArrowKey
    include Rune::Logger::Logging

    using Rune::Patches::StringRefinements

    OPERATION_CODES = [86].freeze
  # Parses the ArrowKeyPacket
  def decode(_)
    debug "Camera Rotation: [Roll]: #{@buffer.decode_i16le} || [Yaw]: #{@buffer.decode_i16le}"
  end
  end
end


