module Rune::Contracts
  # A DataContract is used to validate data that is sent over the socket
  class DataContract < Dry::Validation::Contract
    schema do
      required(:payload).value(:string)
    end

    rule(:payload) do
      key(:payload).failure('length cannot be zero') if value.length.zero?
      key(:payload).failure('length cannot be negative') if value.length.negative?
      key(:payload).failure('is empty') if value.empty?
      key(:payload).failure('has invalid data') if value.bytes.all?(&:zero?)
    end
  end
end

