module Rune::Game
  class Service < Rune::Core::Service

    setting :player do
      setting :max_contexts, default: ENV['RRB_GAME_MAX_CONTEXTS']&.to_i || 255
    end

    setting :mob do
      setting :max_mobs,     default: ENV['RRB_GAME_MAX_MOBS']&.to_i || 255
    end

    def prepare(options)
      register('game.world', Rune::Game::World.new)
      cache = Rune::Cache.service
      register('game.collision', Rune::Game::Map::Collision::Builder.new(cache['cache.maps'], cache['cache.definitions.loc']).build)
    end

    def stop
      self['game.world'].shutdown
    end
  end
end


