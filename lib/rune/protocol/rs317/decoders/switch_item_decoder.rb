module Rune::Protocol::Decoders
  module SwitchItem
    using Rune::Patches::StringRefinements


    # The SwitchItemPacket's operation code.
    # @return [Array<Integer>] the SwitchItemPacket's operation code.
    OPERATION_CODES = [214].freeze

  # Parses the SwitchItemPacket
  # @param context [Rune::Game::Entity::Context] the context to decode for
  def decode(context)
    interface = read_short(false, :ADD, :LITTLE)
    insert = read_byte(false, :NEGATE).positive? # This will matter when bank is implemented
    old_slot = read_short(false, :ADD, :LITTLE)
    new_slot = read_short(false, :STD, :LITTLE)

    case interface
    when 3214
      if old_slot >= 0 &&
         new_slot >= 0 &&
         old_slot <= context.inventory[:container].limit &&
         new_slot <= context.inventory[:container].limit
        context.inventory[:container].swap(old_slot, new_slot)
        context.update(:inventory)
      end
      log "Got Inventory SwitchItemClick: [old_slot]: #{old_slot} || [new_slot]: #{new_slot} || [inserting]: #{_insert} || [interface]: #{interface}"
    when 1688
      log "Got Equipment SwitchItemClick: [old_slot]: #{old_slot} || [new_slot]: #{new_slot} || [inserting]: #{_insert} || [interface]: #{interface}"
    else
      err "Unrecognized SwitchItemClick: [old_slot]: #{old_slot} || [new_slot]: #{new_slot} || [inserting]: #{_insert} || [interface]: #{interface}"
    end
  end
  end
end


