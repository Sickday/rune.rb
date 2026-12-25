module Rune::Contracts
  class RSAContract < Dry::Validation::Contract

    schema do
      required(:operation_code).value(:integer)
    end

    rule(:operation_code) do
      if values[:operation_code] != 10
        key.failure('invalid operation code for RSA decoding')
      end
    end
  end
end