module Rune::Protocol::Decoders
  module Ping
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    # The operation codes for the PingPacket.
    # @return [Array<Integer>] the operation codes for the PingPacket.
    OPERATION_CODES = [77, 78, 165, 189, 210, 226, 121].freeze

  # Parses the PingPacket
  def decode(context)
    if context.client.metadata[:stage] == :idle
      context.client.metadata[:stage] = :ready
    end
  end
  end
end


