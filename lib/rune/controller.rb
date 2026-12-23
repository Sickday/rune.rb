# Rune - A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
# @title Rune
# @author Patrick W.
# @since 0.1.0
module Rune
  # Main controller service
  class Controller < Rune::Core::Service

    def options(options = {})
      {
        cache: { run: true },
        network: { run: true },
        database: { run: true },
        game: { run: true },
        proto: { run: true }
      }.merge(options)
    end

    # Prepares all systems for runtime.
    def prepare(opt = options({}))
      # Dotenv.load!('.env')

      Rune::Cache.service.prepare(opt[:cache]) if opt[:cache][:run]
      Rune::Network.service.prepare(opt[:network]) if opt[:network][:run]
      Rune::Database.service.prepare(opt[:database]) if opt[:database][:run]
      Rune::Game.service.prepare(opt[:game]) if opt[:game][:run]
      Rune::Protocol.service.prepare(opt[:proto]) if opt[:proto][:run]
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


