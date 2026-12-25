module Rune::Contracts
  class ConnectionContract < Dry::Validation::Contract
    schema do
      required(:connection_type).filled(:integer)
    end

    rule(:connection_type) do
      key.failure('must be a valid connection type.') unless Rune::Network::CONNECTION_TYPES.key?(value)
    end
  end
end

