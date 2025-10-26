module Rune::Protocol::Decoders

  module ActionClick

    # The operation code(s) of the ActionClick
    # @return [Array<Integer>]
    OPERATION_CODES = [3, 91, 158, 177, 231].freeze

    # Parses the ActionClick
    # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      case @operation_code
      when 3 # First
        item_id = @payload.read_short(false, :ADD)
        interface = @payload.read_short
        slot = @payload.read_short

        # Equipping items.
        if context.add_item(Rune::Game::Item::Stack.new(item_id)) && interface == 1688
          context.unequip(slot)
          context.update(:equipment)
          context.update(:inventory)
        else
          @session.write_message(:sys_text, message: "You don't have enough space in your inventory to do this.")
        end
      when 177 # Second
        slot = @payload.read_short(false, :ADD)
        item_id = @payload.read_short(false, :STD, :LITTLE)
        interface = @payload.read_short(false, :STD, :LITTLE)
      when 91 # Third
        item_id = @payload.read_short(false, :STD, :LITTLE)
        slot = @payload.read_short(false, :ADD, :LITTLE)
        interface = read_short
      when 231 # Fourth
        interface = @payload.read_short(false, :ADD, :LITTLE)
        slot = @payload.read_short(false, :STD, :LITTLE)
        item_id = @payload.read_short
      when 158 # Fifth
        slot = @payload.read_short(false, :ADD, :LITTLE)
        item_id = @payload.read_short(false, :ADD, :LITTLE)
        interface = @payload.read_short(false, :STD, :LITTLE)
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
        log "Got Inventory Tab ActionClick: [slot]: #{slot} || [item]: #{item_id} || [interface]: #{interface}"
      when 1688 # EquipmentTab
        log "Got Equipment Tab ActionClick: [slot]: #{slot} || [item]: #{item_id} || [interface]: #{interface}"
      else log! "ActionClick : [slot]: #{slot} || [item]: #{item_id} || [interface]: #{interface}"
      end
    end
  end
end


