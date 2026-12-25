module Rune::Game

  # Represents a stack of Items.
  class ItemStack


    attr :definition, :id
    attr_accessor :size

    # Called when a new ItemStack is created.
    # @param id [Integer] the id of the Item
    # @param amount [Integer] the initial amount of the stack.
    def initialize(id, amount = 1)
      @id = id
      @definition = Rune::Cache.service['cache.definitions.item'][id == -1 ? 0 : id]
      @size = amount
    end

    # Returns serialized dump of this Stack.
    # @return [String] A dump of this Stack
    def to_json(*_args)
      Rune::Game::ItemStack.dump(self)
    end
    alias dump to_json

    class << self
      # Returns a serialized dump of the passed Stack object.
      # @param stack [Rune::GameItem::Stack] the Stack to dump
      def dump(stack)
        Oj.dump({ id: stack.id, amount: stack.size }, mode: :compat, use_as_json: true)
      end

      # Restores a serialized dump of a Stack object.
      # @param data [Hash] a serialized dump
      def restore(data)
        Rune::Game::ItemStack.new(data[:id], data[:amount])
      end
    end
  end
end


