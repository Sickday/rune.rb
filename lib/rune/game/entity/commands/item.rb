module Rune::Game::Entity::Commands

  # A Command to spawn items for the player.
  class Item < Rune::Game::Entity::Command
    include Rune::Logger::Logging

    def execute
      unless @assets[:command].size >= 2
        @assets[:context].client.channel.write_packets([
          { type: :SystemTextMessage, data: { message: "Not enough parameters for this command! Required: 2 or more, Provided: #{@assets[:command].size}"} }
        ])
        return
      end
      stack = Rune::Game::ItemStack.new(@assets[:command][0].to_i)
      if stack.definition.stackable?
        stack.size = @assets[:command][1].to_i
        result = @assets[:context].inventory[:container].add(stack)
        if result
          @assets[:context].update(:inventory)
          log "Added item #{stack.definition.name} x #{stack.size}"
        else
          log "Failed to add item #{stack.definition.name} x #{stack.size}"
        end
      else
        @assets[:command][1].to_i.times do
          result = @assets[:context].inventory[:container].add(stack)
          if result
            @assets[:context].update(:inventory)
            log "Added item #{stack.definition.name} x #{stack.size}"
          else
            log "Failed to add item #{stack.definition.name} x #{stack.size}"
          end
        end
      end
    end
  end
end


