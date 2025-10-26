module Rune::Game::Entity

  # A Command that is executed by a context entity.
  class Command

    # Called when a new Command object is created
    # @param assets [Hash] the assets for command execution.
    def initialize(assets)
      @context = assets[:context]
      @world = @context.world
      @command = assets[:command]
      @message = assets[:message]
      @assets = assets
      execute
    end

    # Executes the Command.
    def execute; end
  end
end


