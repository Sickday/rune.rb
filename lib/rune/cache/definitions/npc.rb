module Rune::Cache::Definitions
  class NPC < Rune::Cache::Decoder
    using Rune::Patches::StringRefinements

    attr_reader :id, :name, :examine, :size, :level, :actions, :stand, :walk, :head_icon,
                :interactable, :on_minimap, :varbit, :varp, :transforms

    def initialize(id, data)
      @id = id
      @size = 1
      @level = @stand = @walk = @head_icon = @varbit = @varp = -1
      @actions = Array.new(5)
      @interactable = @on_minimap = true
      decode(data)
      freeze
    end

    def self.load(config)
      Rune::Cache::Definitions.split(config, 'npc').each_with_index.map { |data, id| new(id, data) }
    end

    private

    def decode(data)
      until (opcode = data.decode_u8).zero?
        case opcode
        when 1, 60 then data.slice!(0, data.decode_u8 * 2)  # models
        when 2 then @name = data.decode_tstring
        when 3 then @examine = data.decode_tstring
        when 12 then @size = data.decode_u8
        when 13 then @stand = optional(data)                # u16, where 0xffff means -1
        when 14 then @walk = optional(data)
        when 17
          @walk = optional(data)
          data.slice!(0, 6)                                 # turning animations
        when 30..34 then @actions[opcode - 30] = action(data) # text, where "hidden" means nil
        when 40 then data.slice!(0, data.decode_u8 * 4)     # recolours
        when 90..92, 97, 98, 103 then data.slice!(0, 2)
        when 93 then @on_minimap = false
        when 95 then @level = data.decode_u16be
        when 99 then nil
        when 100, 101 then data.slice!(0, 1)
        when 102 then @head_icon = optional(data)
        when 106
          @varbit = optional(data)
          @varp = optional(data)
          @transforms = Array.new(data.decode_u8 + 1) { optional(data) }
        when 107 then @interactable = false
        else raise "Unknown opcode #{opcode} in NPC #{@id}!"
        end
      end
    end
  end
end