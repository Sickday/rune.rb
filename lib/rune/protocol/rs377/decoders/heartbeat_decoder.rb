module Rune::Protocol::Decoders
  module Heartbeat
    include Rune::Logger::Logging

    OPERATION_CODES = [248].freeze
    # Parses the Heartbeat
    def decode(context)
      if context.client.metadata[:stage] == :idle
        context.client.metadata[:stage] = :ready
      end
    end
  end
end



