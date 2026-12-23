module Rune::Protocol::Decoders
  module KeepAlive
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    # The operation codes for the PingPacket.
    # @return [Array<Integer>] the operation codes for the PingPacket.
    OPERATION_CODES = [0].freeze

    def decode(_); end
  end
end