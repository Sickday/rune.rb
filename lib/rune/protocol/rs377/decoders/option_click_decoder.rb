module Rune::Protocol::Decoders
  module OptionClick
    OPERATION_CODES = [4, 24, 161, 203, 228].freeze
    # Parses the OptionClick
    # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      case @operation_code
      when 203 # First
        interface = @payload.read_short(false, :ADD)
        slot = @payload.read_short(false, :STD, :LITTLE)
        item_id = @payload.read_short(true, :STD, :LITTLE)
      when 24 # Second
        interface = @payload.read_short(false, :STD, :LITTLE)
        item_id = @payload.read_short(false, :STD, :LITTLE)
        slot = @payload.read_short(false, :ADD) + 1
        item = context.inventory[:container].item_at(slot)
        return unless item # This check is for instances where a context may perform a 5thoptclick followed by this 2ndoptclick. this slot may be nil, so we do nothing and sort of force a proper click.

        old = context.equipment[item.definition[:slot]]
        context.equipment[item.definition[:slot]] = item
        context.inventory[:container].remove_at(slot)
        context.add_item(old, slot) if old.is_a?(Rune::Game::Item::Stack)
        context.update(:equipment)
        context.update(:inventory)
      when 161 # Third
        slot = @payload.read_short(false, :ADD, :LITTLE)
        item_id = @payload.read_short(false, :ADD, :LITTLE)
        interface = @payload.read_short(false, :STD, :LITTLE)
      when 228 # Fourth
        slot = @payload.read_short(false, :STD, :LITTLE)
        item_id = @payload.read_short(false, :ADD)
        interface = @payload.read_short
      when 4 # Fifth
        slot = @payload.read_short(false, :STD, :LITTLE)
        item_id = @payload.read_short(false, :ADD, :LITTLE)
        interface = @payload.read_short(false, :ADD, :LITTLE)
      end

      log_item_click(interface, slot, item_id)
    end

    private

    # Logs the item click
    # @param interface [Integer] the interface ID
    # @param slot [Integer] the slot of the item
    # @param item [Integer] the item ID for the item
    def log_item_click(interface, slot, item)
      case interface
      when 3214
        log "Got Inventory Tab OptionClick: [slot]: #{slot} || [item]: #{item} || [interface]: #{interface}"
      when 1688
        log "Got Equipment Tab OptionClick: [slot]: #{slot} || [item]: #{item} || [interface]: #{interface}"
      else log! "OptionClick: [slot]: #{slot} || [item]: #{item} || [interface]: #{interface}"
      end
    end
  end
end


