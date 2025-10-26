module Rune::Protocol::Encoders
  class LooksBlock
    using Rune::Patches::StringRefinements
    using Rune::Patches::IntegerRefinements

    # @return [Rune::Protocol::BitString]
    attr_reader :buffer

    def initialize
      @buffer = Rune::Protocol::BitString.new
    end

    def reset_looks; @buffer.clear; end

    def generate(appearance, equipment, name_hash, should_reset = true)
      reset_looks if should_reset

      # Gender
      @buffer << appearance.gender.encode_i8

      # Skulled
      @buffer << (appearance.skulled ? 1 : -1).encode_i8

      # HeadIcon
      @buffer << appearance.head_icon.encode_i8

      # Write the appearance normally if there is no morphing.
      if appearance.mob_id == -1
        encode_equipment(equipment, appearance)
        encode_model_color(appearance)
        encode_model_animation
      else # Else write the morph
        encode_morph(appearance)
      end

      # Player's name
      @buffer << name_hash.encode_u64be

      # Combat Level
      @buffer << 3.encode_u8 # profile.skills.combat_level.encode_u8

      # Skill Level
      @buffer << 52.encode_u16be # profile.skills[:total_level].encode_u16be
    end


    # Encodes the equipment of a context to the buffer.
    def encode_equipment(equipment, appearance)
      encode_hat_slot(equipment[:hat])                    # HAT_SLOT
      encode_cape_slot(equipment[:cape])                  # CAPE SLOT
      encode_amulet_slot(equipment[:amulet])              # AMULET_SLOT
      encode_weapon_slot(equipment[:weapon])              # WEAPON_SLOT
      encode_chest_slot(equipment[:chest], appearance)    # CHEST_SLOT
      encode_shield_slot(equipment[:shield])              # SHIELD_SLOT

      # ARMS WITH PLATEBODY SUPPORT.
      if equipment[:chest].nil? || equipment[:chest].id.negative? || equipment[:chest].id.zero?
        @buffer << (0x100 + appearance.arms).encode_u16be
      else
        if %w[platebody brassard leatherbody].any? { |type| equipment[:chest].definition.name.include?(type) }
          @buffer << 0x200.encode_u8
        else
          @buffer << (0x100 + appearance.arms).encode_u16be
        end
      end

      encode_legs_slot(equipment[:legs], appearance)     # LEGS
      encode_helmet_slot(equipment[:hat], appearance)    # HELMET
      encode_gloves_slot(equipment[:gloves], appearance) # GLOVES
      encode_boots_slot(equipment[:boots], appearance)   # BOOTS
      encode_beard_slot(equipment[:hat], appearance)     # BEARD
    rescue StandardError => e
      error 'An error occurred while writing equipment!', e.message
      error e.backtrace&.join("\n")
    end

    # Encodes the model animation of a context to the looks buffer.
    def encode_model_animation
      @buffer << 0x328.encode_u16be # Stand Anim
      @buffer << 0x337.encode_u16be # StandTurn Anim
      @buffer << 0x333.encode_u16be # Walk Anim
      @buffer << 0x334.encode_u16be # Turn 180
      @buffer << 0x335.encode_u16be # Turn 90 Clockwise
      @buffer << 0x336.encode_u16be # Turn 90 Counter-Clockwise
      @buffer << 0x338.encode_u16be # Run Anim
    end

    # Encodes the model color of a context to the buffer.
    def encode_model_color(appearance)
      @buffer << appearance.hair_color.encode_u8       # Hair color
      @buffer << appearance.torso_color.encode_u8      # Torso color
      @buffer << appearance.leg_color.encode_u8       # Leg color
      @buffer << appearance.feet_color.encode_u8       # Feet color
      @buffer << appearance.skin_color.encode_u8       # Skin color
    end

    # Encodes the mob morphing bytes of a context to the message
    def encode_morph(appearance)
      @buffer << -1.encode_u16be
      @buffer << appearance.mob_id.encode_u16be
    end

    def encode_hat_slot(slot)
      # HAT SLOT
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << 0.encode_u8
      else
        @buffer << (0x200 + slot.id).encode_u16be
      end
    end

    def encode_cape_slot(slot)
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << 0.encode_u8
      else
        @buffer << (0x200 + slot.id).encode_u16be
      end
    end

    def encode_amulet_slot(slot)
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << 0.encode_u8
      else
        @buffer << (0x200 + slot.id).encode_u16be
      end
    end

    def encode_weapon_slot(slot)
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << 0.encode_u8
      else
        @buffer << (0x200 + slot.id).encode_u16be
      end
    end

    def encode_chest_slot(slot, appearance)
      if slot.nil? || slot.id.negative? || slot.id.zero? # Item is in slot?
        @buffer << (0x100 + appearance.chest).encode_u16be # Write mask + chest appearance id
      else
        @buffer << (0x200 + slot.id).encode_u16be # Write mask + item id
      end
    end

    def encode_shield_slot(slot)
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << 0.encode_u8
      else
        @buffer << (0x200 + slot.id).encode_u16be # Write mask + item id
      end
    end

    def encode_legs_slot(slot, appearance)
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << (0x100 + appearance.legs).encode_u16be
      else
        @buffer << (0x200 + slot.id).encode_u16be
      end
    end

    def encode_helmet_slot(slot, appearance)
      if slot.nil? || slot.id.negative? || slot.id.zero? || slot.definition[:full_mask]
        @buffer << (0x100 + appearance.head).encode_u16be
      else
        @buffer << 0.encode_u8
      end
    end

    def encode_gloves_slot(slot, appearance)
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << (0x100 + appearance.hands).encode_u16be
      else
        @buffer << (0x200 + slot.id).encode_u16be
      end
    end

    def encode_boots_slot(slot, appearance)
      if slot.nil? || slot.id.negative? || slot.id.zero?
        @buffer << (0x100 + appearance.feet).encode_u16be
      else
        @buffer << (0x200 + slot.id).encode_u16be
      end
    end

    def encode_beard_slot(slot, appearance)
      if (slot.nil? || slot.id.negative? || slot.id.zero?) && (appearance.gender == 1 || slot.definition[:full_mask])
        @buffer << (0x100 + appearance.beard).encode_u16be
      else
        @buffer << 0.encode_u8
      end
    end
  end
end