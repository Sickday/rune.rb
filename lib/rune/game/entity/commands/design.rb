module Rune::Game::Entity::Commands

  # A Command to dispatch the Character Design interface to the player.
  class Design < Rune::Game::Entity::Command
    def execute
      @assets[:context].session.write_message(:interface, id: 3559)
    end
  end
end


