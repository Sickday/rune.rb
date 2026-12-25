module Rune::Cache::Definitions
  class Item < Rune::Cache::Decoder
    using Rune::Patches::StringRefinements

    attr_reader :id, :name, :examine, :stackable, :base_value, :members,
                :ground_actions, :inventory_actions, :linked_item, :noted_template,
                :team

    def initialize(id, data)
      @id = id
      @name = "Unknown name"
      @base_value = 1
      @stackable = @members = false
      @linked_item = @noted_template = -1
      @team = 0
      @ground_actions = Array.new(5)
      @inventory_actions = Array.new(5)
      decode(data)
    end

    def self.load(config)
      definitions = Rune::Cache::Definitions.split(config, 'obj').each_with_index.map do |data, id|
        new(id, data)
      end

      definitions.select(&:noted?).each { |note| note.copy(definitions[note.linked_item]) }
      definitions.each(&:freeze)
    end

    def noted?; @noted_template != -1 end

    def members?; @members end

    def stackable?; @stackable; end

    def copy(item)
      @name = item.name
      @base_value = item.base_value
      @members = item.members
      @stackable = true
      @examine = "Swap this note at any bank for #{item.name.start_with?(/[AEIOU]/) ? 'an' : 'a'} #{item.name}."
    end

    private

    def decode(data)
      until (opcode = data.decode_u8).zero?
        case opcode
        when 2 then @name = data.decode_tstring
        when 3 then @examine = data.decode_tstring
        when 11 then @stackable = true
        when 12 then @base_value = data.decode_i32be
        when 16 then @members = true
        when 30..34 then @ground_actions[opcode - 30] = action(data)
        when 35..39 then @inventory_actions[opcode - 35] = data.decode_tstring
        when 97 then @linked_item = data.decode_u16be
        when 98 then @noted_template = data.decode_u16be
        when 115 then @team = data.decode_u8
        when 1, 4..8, 10, 24, 26, 78, 79, 90..93, 95, 110..112 then 2.times { data.decode_u8 }
        when 23, 25 then 3.times { data.decode_u8 }
        when 100..109 then 4.times { data.decode_u8 }
        when 113, 114 then data.decode_u8
        when 40
          count = data.decode_u8
          (count * 4).times { data.decode_u8 }
        else raise "Unknown opcode #{opcode} in Item #{@id}!"
        end
      end
    end
  end
end