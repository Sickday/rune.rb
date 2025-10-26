module Rune::Database::Models
  class PlayerItems < Sequel::Model(Rune::Database.service['database.players'][:player_items])
    set_primary_key :identifier


    def load_inventory(initial: false)
      return default_inventory if initial

      parsed = Rune::Utils::Text.parse_json(inventory)
      return default_inventory if parsed.nil? || parsed.empty?

      inventory = default_inventory
      inventory_data = {}.tap do |eq|
        parsed.each do |slot, stack|
          eq[slot.to_i] = Rune::Game::ItemStack.restore(stack) unless stack.nil?
        end
      end

      inventory[:container].from(inventory_data)
      inventory
    end

    def load_bank

    end

    def load_equipment(initial: false)
      return default_equipment if initial


      parsed = Rune::Utils::Text.parse_json(equipment)
      return default_equipment if parsed.nil? || parsed.empty?

      {}.tap do |eq|
        parsed.each do |slot, stack|
          eq[slot.to_sym] = Rune::Game::ItemStack.restore(id: stack['id'].to_i, amount: stack['amount'].to_i) unless stack.nil?
        end
      end
    end

    def save_inventory(inventory_data)
      update(inventory: Rune::Utils::Text.dump_json(inventory_data))
    end

    def save_bank(bank_data)

    end

    def save_equipment(equipment_data)
      update(equipment: Rune::Utils::Text.dump_json(equipment_data))
    end

    def default_equipment
      { hat: nil,
        cape: nil,
        amulet: nil,
        weapon: nil,
        chest: nil,
        shield: nil,
        legs: nil,
        gloves: nil,
        boots: nil,
        ring: nil,
        arrows: nil }
    end

    def default_inventory
      {
        container: Rune::Game::ItemContainer.new(28, stackable: false),
        weight: 0
      }
    end
  end
end