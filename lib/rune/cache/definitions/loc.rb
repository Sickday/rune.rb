module Rune::Cache::Definitions
  class Loc < Rune::Cache::Decoder
    using Rune::Patches::StringRefinements

    attr_reader :id, :name, :examine, :size,
                :solid, :blocks_projectiles, :interactable,
                :animation, :actions, :blocked_sides, :decorative,  :holds_items,
                :varp, :varbit, :transforms, :shape

    LocSize = Struct.new(:x, :y)
    SCENERY = 0xA

    def initialize(id, data)
      @id = id
      @actions = Array.new(5)
      @size = LocSize.new(1, 1)
      @solid = true
      @blocked_sides = 0
      @blocks_projectiles = true
      @decorative = false
      @animation = @varbit = @varp = -1
      decode(data)
      infer
    end

    def self.load(config)
      Rune::Cache::Definitions.split(config, 'loc').each_with_index.map do |data, id|
        new(id, data)
      end.each(&:freeze)
    end


    private

    def decode(data)
      until (opcode = data.decode_u8).zero?
        case opcode
        when 1
          shapes = Array.new(data.decode_u8) do
            2.times { data.decode_u8 }
            data.decode_u8
          end
          @shape ||= shapes.first
        when 2 then @name = data.decode_tstring
        when 3 then @examine = data.decode_tstring
        when 5
          count = data.decode_u8
          (count * 2).times { data.decode_u8 }
          @shape ||= SCENERY if count.positive?
        when 14 then @size.x = data.decode_u8
        when 15 then @size.y = data.decode_u8
        when 17 then @solid = false
        when 18 then @blocks_projectiles = false
        when 19 then @interactable = data.decode_u8 == 1
        when 24 then @animation = optional(data)
        when 30..34 then @actions[opcode - 30] = action(data)
        when 69 then @blocked_sides = data.decode_u8
        when 74 then @decorative = true
        when 75 then @holds_items = data.decode_u8 == 1
        when 77
          @varbit = optional(data)
          @varp = optional(data)
          @transforms = Array.new(data.decode_u8 + 1) { optional(data) }
        when 21..23, 62, 64, 73 then next
        when 28, 29, 39 then data.decode_u8
        when 60, 65..68, 70..72 then 2.times { data.decode_u8 }
        when 35..38 then data.decode_tstring
        when 40 then  (data.decode_u8 * 4).times { data.decode_u8 }
        else raise "Unknown opcode #{opcode} in Loc #{@id}!"
        end
      end
    end

    # The cache doesn't explicitly state everything about a Loc, so we basically have to infer some defaults. (We gotta guess lol.)
    def infer
      @interactable = @shape == SCENERY || @actions.any? if @interactable.nil?
      @solid = @blocks_projectiles = false if @decorative
      @holds_items = @solid if @holds_items.nil?
    end
  end
end