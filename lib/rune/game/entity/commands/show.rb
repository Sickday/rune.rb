module Rune::Game::Entity::Commands

  class Show < Rune::Game::Entity::Command

    def execute
      unless @command.size >= 1
        @context.session.write_message(:SystemTextMessage, message: 'Invalid arguments!')
        @context.session.write_message(:SystemTextMessage, message: 'Usage:')
        @context.session.write_message(:SystemTextMessage, message: '::show <id>')
        return
      end

      log Rune::GLOBAL[:COLOR].green("Writing interface: #{@command[0].to_i}")
      @context.session.write_message(:DisplayInterfaceMessage, id: @command[0].to_i)
    end
  end
end

