
# A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
# @title rune.rb
# @author Patrick W.
# @since 0.1.0
module Rune

  # The Core module contains the core classes and modules of the Rune.rb framework.
  module Core
    autoload :Identifiable,       'rune/core/identifiable'
    autoload :Logging,            'rune/core/logging'
    autoload :Service,            'rune/core/service'
    autoload :Utils,              'rune/core/utils'
  end

  module Utils
    autoload :Name,               'rune/utils/name'
    autoload :Text,               'rune/utils/text'
  end

  # The Patches module contains all common patches to core classes.
  module Patches
    autoload :IntegerRefinements, 'rune/patches/integer_refinements'
    autoload :SetRefinements,     'rune/patches/set_refinements'
    autoload :StringRefinements,  'rune/patches/string_refinements'
  end

  # The Logger utility for the Rune framework.
  # @return [Console::Logger] the logger instance.
  def self.logger
    Console.logger
  end
end
