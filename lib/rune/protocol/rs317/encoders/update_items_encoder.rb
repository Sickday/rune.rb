module Rune::Protocol::Encoders
  class UpdateItems < Rune::Network::Packet

    # Constructs a new ContextInventory.
    # @param data [Hash] inventory data including items, amounts and corresponding slots
    def initialize(data)
      super('', op_code: 53, type: :VARIABLE_SHORT)

      # ContextInventoryForm ID
      encode(3214, type: :short)

      # Container length
      encode(data[:size], type: :short)

      data[:data].each do |_slot_id, item_stack|

        id = item_stack.nil? || item_stack.id.nil? || item_stack.id.negative? ? -1 : item_stack.id
        amount = item_stack.nil? || item_stack.size.nil? || item_stack.size.negative? ? 0 : item_stack.size

        if amount > 254
          encode(0xFF, type: :byte)
          encode(amount, type: :int, order: :INVERSE_MIDDLE)
        else
          encode(amount, type: :byte)
        end

        encode(id + 1, type: :short, mutation: :ADD, order: :LITTLE)
      end
    end
  end
end


