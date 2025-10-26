module Rune::Protocol::Encoders
  class UpdateSlottedItem < Rune::Network::Packet

    # Constructs a new UpdateSlottedItem
    # @param data [Hash] data containing items, amounts and slots
    def initialize(data)
      super('', op_code: 134, type: :VARIABLE_SHORT)
      encode(1688, type: :short) # EquipmentForm ID
      encode(data[:slot].to_i, type: :smart)

      id = data[:slot_data].is_a?(Integer) || data[:slot_data].nil? ? -1 : data[:slot_data].id
      amount = data[:slot_data].is_a?(Integer) || data[:slot_data].nil? ? 0 : data[:slot_data].size

      encode(id + 1, type: :short, mutation: :STD, order: :BIG)
      if amount > 254
        encode(0xFF, type: :byte)
        encode(amount, type: :int)
      else
        encode(amount, type: :byte)
      end
    end
  end
end


