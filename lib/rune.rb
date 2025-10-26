# frozen_string_literal: true

require 'concurrent'
require 'druuid'
require 'dry/configurable'
require 'dry/container'
require 'dotenv'
require 'ffi'
require 'isaac' unless RUBY_ENGINE == 'jruby'
require 'logging'
require 'securerandom'
require 'singleton'
require 'socket'
require 'sorted_set'
require 'pastel'
require 'pry'
require 'zlib'
require RUBY_ENGINE != 'jruby' ? 'oj' : 'json'


Dir["#{File.dirname(__FILE__)}/#{File.basename(__FILE__, '.rb')}/**/*.rb"].each { |file| $LOAD_PATH.unshift(file) }
$LOAD_PATH.unshift(File.dirname(__FILE__))

# A game server written in Ruby aiming to target the 2006 era of the popular MMORPG, RuneScape.
#
# @title rune.rb
# @author Patrick W.
# @since 0.2.0
module Rune
  autoload :Core,                       'rune/core'             # Common objects, modules, and helpers.
  autoload :Contracts,                  'rune/contracts'        # Contract-related objects, modules, and helpers.
  autoload :Controller,                 'rune/controller'       # Application Controller
  autoload :Cache,                      'rune/cache'            # Cache-related objects, modules, and helpers.
  autoload :Database,                   'rune/database'         # Database-related objects, modules, and helpers.
  autoload :Game,                       'rune/game'             # Game-related objects, modules, and helpers.
  autoload :Logger,                     'rune/core/logger'      # Logger module
  autoload :Network,                    'rune/network'          # Network-related objects, modules, and helpers.
  autoload :Patches,                    'rune/core'             # Patches.
  autoload :Protocol,                   'rune/protocol'         # Protocol-related objects, modules, and helpers.

  # The main service of the application.
  # @return [Rune::Controller] the controller service.
  def self.controller; Rune::Controller.instance end

  include Logger
end
