require 'concurrent'
# Rune - A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
#
# @author Patrick W.
# @since 0.0.1
module Rune

  # Game-related objects, modules, and classes.
  module Game
    autoload :Service,                'rune/game/service'
    autoload :World,                  'rune/game/world'

    # Entity-related objects, models, and helpers.
    module Entity
      autoload :Context,              'rune/game/entity/context'
      autoload :Mob,                  'rune/game/entity/mob'
      autoload :List,                 'rune/game/entity/list'
      autoload :Herd,                 'rune/game/entity/herd'
      autoload :Animation,            'rune/game/entity/models/animation'
      autoload :Command,              'rune/game/entity/models/command'
      autoload :Graphic,              'rune/game/entity/models/graphic'
      autoload :ChatMessage,          'rune/game/entity/models/chat_message'

      # Commands executable by an entity.
      module Commands
        autoload :Ascend,             'rune/game/entity/commands/ascend'
        autoload :Animation,          'rune/game/entity/commands/animation'
        autoload :Ban,                'rune/game/entity/commands/ban'
        autoload :Descend,            'rune/game/entity/commands/descend'
        autoload :Design,             'rune/game/entity/commands/design'
        autoload :Graphic,            'rune/game/entity/commands/graphic'
        autoload :Item,               'rune/game/entity/commands/item'
        autoload :Morph,              'rune/game/entity/commands/morph'
        autoload :Position,           'rune/game/entity/commands/position'
        autoload :To,                 'rune/game/entity/commands/to'
        autoload :Show,               'rune/game/entity/commands/show'
      end

      # Helper functions and objects used by an entity
      module Helpers
        autoload :Command,              'rune/game/entity/helpers/command'
        autoload :Chat,                 'rune/game/entity/helpers/chat'
        autoload :Flags,                'rune/game/entity/helpers/flags'
        autoload :Looks,                'rune/game/entity/helpers/looks'
        autoload :Movement,             'rune/game/entity/helpers/movement'
        autoload :State,                'rune/game/entity/helpers/state'
      end
    end

    autoload :ItemStack,              'rune/game/item_stack'
    autoload :ItemContainer,          'rune/game/item_container'

    # @!attribute [r] PLACEHOLDER_ITEM
    # @return [Rune::Game::ItemStack] the placeholder item stack.
    # PLACEHOLDER_ITEM = Rune::Game::ItemStack.new(-1, 0).freeze

    # @!attribute [r] EQUIPMENT_SLOTS
    # @return [Hash] A map of equipment slots.
    EQUIPMENT_SLOTS = { 0 => :HAT, 1 => :CAPE, 2 => :AMULET, 3 => :WEAPON, 4 => :CHEST, 5 => :SHIELD,
                        7 => :LEGS, 9 => :HANDS, 10 => :FEET, 12 => :RING, 13 => :AMMO }.freeze

    # @!attribute [r] MAX_SIZE
    # @return [Integer] the max item size
    MAX_ITEM_STACK_SIZE = (2**31 - 1)

    # @!attribute [r] EVENT_PRIORITIES
    # @return [Hash] A map of event priorities.
    EVENT_PRIORITIES = { HIGH: 1, MEDIUM: 2, LOW: 3 }.freeze

    autoload :Event,                'rune/game/event'
    autoload :EventStack,           'rune/game/event_stack'
    autoload :Synchronization,      'rune/game/synchronization'

    # Models, functions, and objects related to coordinating and mapping the virtual game world
    module Map
      autoload :Constants,            'rune/game/map/constants'
      autoload :Position,             'rune/game/map/position'
      autoload :Direction,            'rune/game/map/direction'
      autoload :Regional,             'rune/game/map/regional'

      module Collision
        autoload :Builder,            'rune/game/map/collision/builder'
        autoload :Matrix,             'rune/game/map/collision/matrix'
        autoload :Flag,               'rune/game/map/collision/flag'
      end

      include Rune::Game::Map::Constants
    end

    # The Game service
    # @return [Rune::Game::Service] the game service.
    def self.service
      Rune::Game::Service.instance
    end
  end
end

