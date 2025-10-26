module Rune::Protocol::Decoders
  module LoadRegion
    include Rune::Logger::Logging

    OPERATION_CODES = [6].freeze

    def decode(ctx)
      info "(#{ctx.signature}) Region loaded!"
    end
  end
end