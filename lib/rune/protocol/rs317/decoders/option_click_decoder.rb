module Rune::Protocol::Decoders
  module OptionClick
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    OPERATION_CODES = [122, 41, 16, 75, 87].freeze

  # Parses the OptionClickPacket
  # @param context [Rune::Game::Entity::Context] the context to decode for
  def decode(context)
    case @operation_code
    when 122 # First
      interface = decode(type: :short, signed: true, mutation: :ADD, order: :LITTLE)
      slot = decode(type: :short, signed: false, mutation: :ADD)
      item_id = decode(type: :short, signed: true, mutation: :STD, order: :LITTLE)
    when 41 # Second
      item_id = decode(type: :short)
      puts "id: #{item_id}"
      slot = (decode(type: :short, signed: false, mutation: :ADD) & 0xFF) + 1
      puts "slot: #{slot}"
      interface = decode(type: :short, signed: false, mutation: :ADD)
      item = context.inventory[:container].at(slot)
      puts "item: #{item.inspect}"
      return unless item # This check is for instances where a context may perform a 5thoptclick followed by this 2ndoptclick. this slot may be nil, so we do nothing and sort of force a proper click.

      puts "Context eq: #{context.equipment}"
      puts "item def: #{item.definition.equipment}"
      puts "#{item.definition.inspect}"
      old = context.equipment[Rune::Game::EQUIPMENT_SLOTS[item.definition.equipment[:slot]]]
      context.equipment[Rune::Game::EQUIPMENT_SLOTS[item.definition.equipment[:slot]]] = item
      # todo: Check if invent is full. If it's full no-op.
      context.inventory[:container].remove_at(slot)
      context.inventory[:container].add(old) if old.is_a?(Rune::Game::ItemStack)
      context.update(:equipment)
      context.update(:inventory)
    when 16 # Third
      item_id = decode(type: :short, signed: false, mutation: :ADD)
      slot = decode(type: :short,signed: false, mutation: :ADD, order: :LITTLE)
      interface = decode(type: :short,signed: false, mutation: :ADD, order: :LITTLE)
    when 75 # Fourth
      interface = decode(type: :short,signed: false, mutation: :ADD, order: :LITTLE)
      slot = decode(type: :short,signed: false, mutation: :STD, order: :LITTLE)
      item_id = decode(type: :short,signed: false, mutation: :ADD)
    when 87 # Fifth
      item_id = decode(type: :short,signed: false, mutation: :ADD)
      interface = decode(type: :short)
      slot = decode(type: :short, signed: false, mutation: :ADD) + 1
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
    else
      err "Unhandled OptionClick: [slot]: #{slot} || [item]: #{item} || [interface]: #{interface}"
    end
  end
  end
end


