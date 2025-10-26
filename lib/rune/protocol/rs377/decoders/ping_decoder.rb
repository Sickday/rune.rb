module Rune::Protocol::Decoders
  module Ping
    include Rune::Logger::Logging

    OPERATION_CODES = [40, 244].freeze

    # Parses the Ping
    def decode(context)
      if context.client.metadata[:stage] == :idle
        context.client.metadata[:stage] = :ready
      end
    end
  end
end


