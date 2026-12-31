module Rune::Game::Entity
  class List
    def initialize(capacity: Rune::Game.service.config.player.max_contexts); @slots = Array.new(capacity, nil) end

    def free_index; @slots.find_index(nil) end

    def occupied_index(occupant); @slots.find_index(occupant) end

    def occupied?(index); @slots[index] != nil end

    def <<(occupant); @slots[free_index] = occupant end

    def []=(index, occupant); @slots[index] = occupant end

    def [](index); @slots[index] end

    def delete(occupant)
      return unless @slots.member?(occupant)

      @slots[occupied_index(occupant)] = nil
    end

    def each(&blk); @slots.compact.each(&blk) if block_given? end

    def count; @slots.count {|occupant| !occupant.nil? } end

    def empty?; @slots.all?(&:nil?) end

    def to_a; @slots.compact.sort_by(&:index); end
  end
end