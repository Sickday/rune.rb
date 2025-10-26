# Rune - A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
# @title Rune
# @author Patrick W.
# @since 0.1.0
module Rune
  # Main controller service
  class Controller < Rune::Core::Service

    # Prepares all systems for runtime.
    def prepare
      #Dotenv.load!('.env')

      Rune::Cache.service.prepare
      Rune::Network.service.prepare
      Rune::Database.service.prepare
      Rune::Game.service.prepare
      Rune::Protocol.service.prepare
    end

    # Immediately starts a shutdown of all systems and breaks the game loop.
    def stop
      Thread.new do
        Rune::Network.service.stop
        Rune::Game.service.stop
      end

      exit(0)
    end
  end
end


