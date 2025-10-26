require 'sequel'

# Rune - A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
# @title Rune
# @author Patrick W.
# @since 0.1.0
module Rune
  # Database-related objects, modules, and classes.
  module Database
    autoload :Service, 'rune/database/service'

    # The Models module contains all database models.
    module Models
      autoload :PlayerProfile,                    'rune/database/models/player_profile'
      autoload :PlayerAttributes,                 'rune/database/models/player_attributes'
      autoload :PlayerAppearance,                 'rune/database/models/player_appearance'
      autoload :PlayerItems,                      'rune/database/models/player_items'
      autoload :PlayerLocation,                   'rune/database/models/player_location'
      autoload :PlayerStatus,                     'rune/database/models/player_status'
      autoload :PlayerSkills,                     'rune/database/models/player_skills'

      autoload :Item,                             'rune/database/models/item'
      autoload :Equipment,                        'rune/database/models/equipment'
    end

    # The Seeders module contains all database seeders.
    module Seeders
      autoload :PlayerProfile,                    'rune/database/seeders/player_profile'
    end

    # The Database Service
    # @return [Rune::Database::Service] the database service.
    def self.service
      Rune::Database::Service.instance
    end
  end
end

