module Rune::Contracts
  class PacketContract < Dry::Validation::Contract
    schema do
      required(:operation_code).value(:integer)
      required(:length).value(:integer)
    end

    rule(:operation_code) do
      if !Rune::Network::CONNECTION_TYPES.key?(value) && !Rune::Protocol.service['protocol.decoders'].key?(value)
        key(:operation_code).failure("is not a recognized opcode for protocol. [#{Rune::Protocol::Service.version}, opcode: #{value}].")
      end

      unless Rune::Protocol.service['protocol.packet_lengths'].key?(value)
        key(:operation_code).failure("does not have an expected packet length for protocol. [#{Rune::Protocol::Service.version}, opcode: #{value}].")
      end
    end

    rule(:operation_code, :length) do
      expected_length = Rune::Protocol.service['protocol.packet_lengths'][values[:operation_code]]

      unless expected_length.zero? || expected_length.negative?
        if values[:length] < expected_length
          key(:length).failure("is too short for opcode. [#{values[:operation_code]}, expected: #{expected_length}, got: #{values[:length]}].")
        end

        if values[:length] > expected_length
          key(:length).failure("is too long for opcode. [#{values[:operation_code]}, expected: #{expected_length}, got: #{values[:length]}].")
        end
      end
    end
  end
end

