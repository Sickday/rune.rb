module Rune::Game::Entity::Helpers::Command

  # Initializes the Instance#commands hash and populates it with recognizable commands.
  def load_commands
    @commands = {
      Animation: Rune::Game::Entity::Commands::Animation,
      Ban: Rune::Game::Entity::Commands::Ban,
      Graphic: Rune::Game::Entity::Commands::Graphic,
      Ascend: Rune::Game::Entity::Commands::Ascend,
      Descend: Rune::Game::Entity::Commands::Descend,
      Design: Rune::Game::Entity::Commands::Design,
      Position: Rune::Game::Entity::Commands::Position,
      Show: Rune::Game::Entity::Commands::Show,
      To: Rune::Game::Entity::Commands::To,
      Item: Rune::Game::Entity::Commands::Item
    }.freeze
  end

  # Attempts to fetch a registered Command object by it's label
  # @param label [Symbol, String] the label that will be used to fetch the Command
  # @return [Rune::Game::Entity::Command, FalseClass] returns the fetched Command object or nil.
  def fetch_command(label)
    @commands[label].nil? ? false : @commands[label]
  end
end

