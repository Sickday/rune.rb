module Rune::Protocol::Decoders
  module Idle
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    # The Operation Codes for this packet.
    # @return [Array<Integer>] the operation codes for this packet.
    OPERATION_CODES = [202].freeze

    def decode(context)
      context.client.disconnect(reason: :idle)
    end
  end
end