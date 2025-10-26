module Rune::Protocol::Decoders
  module ActionClick
    include Rune::Logger::Logging

    # The operation code(s) of the ActionClickPacket
    # @return [Array<Integer>]
    OPERATION_CODES = [145, 117, 43, 129, 135].freeze

    # Parses the ActionClickPacket
    # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      case @operation_code
      when 145 # First
        interface = decode(type: :short, signed: false, mutation: :ADD)
        slot = decode(type: :short, signed: false, mutation: :ADD)
        item_id = decode(type: :short, signed: false, mutation: :ADD)

        # Equipping items.
        if context.inventory[:container].add(Rune::Game::ItemStack.new(item_id)) && interface == 1688
          context.unequip(Rune::Game::EQUIPMENT_SLOTS[slot])
          context.update(:equipment)
          context.update(:inventory)
        else
          context.client.channel.write_packets([{ type: :SystemTextPacket, data: { message:  "You don't have enough space in your inventory to do this." }}])
        end
      when 117 # Second
        interface = read_short(false, :ADD, :LITTLE)
        item_id = read_short(false, :ADD, :LITTLE)
        slot = read_short(false, :STD, :LITTLE)
      when 43 # Third
        interface = read_short(false, :STD, :LITTLE)
        item_id = read_short(false, :ADD)
        slot = read_short(false, :ADD)
      when 129 # Fourth
        slot = read_short(false, :ADD)
        interface = read_short
        item_id = read_short(false, :ADD)
      when 135 # Fifth
        slot = read_short(false, :STD, :LITTLE)
        interface = read_short(false, :ADD)
        item_id = read_short(false, :STD, :LITTLE)
      end
      log_action_click(interface, slot, item_id)
    end

    private

    # Logs the action click
    # @param interface [Integer] the interface ID of the interface where the action ocurred
    # @param slot [Integer] the slot of the item
    # @param item_id [Integer] the item ID
    def log_action_click(interface, slot, item_id)
      case interface
      when 3214 # Inventory = EquipItem or Eat food, or break a teletab (not really)
        log "Got Inventory Tab 1stActionClick: [slot]: #{slot} || [item]: #{item_id} || [interface]: #{interface}"
      when 1688 # EquipmentTab
        log "Got Equipment Tab 1stActionClick: [slot]: #{slot} || [item]: #{item_id} || [interface]: #{interface}"
      else log! "ActionClick: [slot]: #{slot} || [item]: #{item_id} || [interface]: #{interface}"
      end
    end
  end
end


