module Rune::Contracts

  # The HandshakeContract is responsible for validating the handshake packet.
  class HandshakeContract < Dry::Validation::Contract
    schema do
      required(:handshake_type).filled(:integer)
      required(:handshake_size).filled(:integer)
      required(:magic).filled(:integer)
      required(:revision).filled(:integer)
      required(:low_memory).filled(:bool)
      required(:crc).filled(:array)
    end

    rule(:handshake_type) do
      key(:handshake_type)
        .failure(
          text: "#{value} is an invalid handshake type! (Expecting 16, 18)",
          code: Rune::Network::LOGIN_RESPONSES[:REJECTED_SESSION]
        ) unless [16, 18].include?(value)
    end

    rule(:magic) do
      key.failure(
        text: "#{value} is an unexpected magic value! (Expecting #{0xff}",
        code: Rune::Network::LOGIN_RESPONSES[:REJECTED_SESSION]
      ) unless value == 0xff
    end

    rule(:revision) do
      key.failure(
        text: "Client version # #{value} is a not supported by this software! (Expecting #{Rune::Protocol.service.config.version})",
        code: Rune::Network::LOGIN_RESPONSES[:INVALID_REVISION]
      ) unless value == Rune::Protocol.service.config.version
    end
  end
end

