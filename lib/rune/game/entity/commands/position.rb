module Rune::Game::Entity::Commands

  # A command to display the current position of the player.
  class Position < Rune::Game::Entity::Command
    # Executes the Command.
    def execute
      @assets[:context].session.write_message(:SystemTextMessage, message: "You current location is #{@assets[:context].position[:current].inspect}")
    end
  end
end

