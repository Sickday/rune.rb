module Rune::Contracts
  class PacketOperationContract < Dry::Validation::Contract

    schema do
      required(:packet_mode).value(:string)
      required(:operation).value(:symbol)
      optional(:bit_access).value(:bool)
      optional(:mutation).value(:symbol)
      required(:order).filled(:symbol)
    end

    rule(:packet_mode, :operation) do
      if values[:packet_mode] == 'r'
        if values[:operation] == :write || values[:operation] == :write_bit
          key(:operation).failure('cannot perform write when packet is in readable mode.')
        end
      elsif values[:packet_mode] == 'w'
        if values[:operation] == :read || values[:operation] == :read_bit
          key(:operation).failure('cannot perform read when packet is in writeable mode.')
        end
      end
    end

    rule(:bit_access, :packet_mode, :operation) do
      if key?(:bit_access) &&
         values[:bit_access] == false &&
         values[:packet_mode] == 'w' &&
         values[:operation] == :write_bit
        key(:bit_access).failure('cannot be false when performing a write_bit operation.')
      end
    end

    rule(:mutation) do
      key.failure('is an unrecognized mutation.') if key? && !Rune::Protocol::BYTE_MUTATIONS.include?(values[:mutation])
    end

    rule(:order) do
      key.failure('is an unrecognized byte order.') if key? && !Rune::Protocol::BYTE_ORDERS.include?(values[:order])
    end
  end
end

