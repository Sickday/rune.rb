# Rune - A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
# @title Rune
# @author Patrick W.
# @since 0.1.0
module Rune
  # The Network module contains all network-related classes and modules.
  module Network
    # The Jaggrab indicies
    # @return [Hash<String, Integer>] the jaggrab indicies.
    JAGGRAB_INDICIES = {
      'title' => 1,
      'config' => 2,
      'interface' => 3,
      'media' => 4,
      'versionlist' => 5,
      'textures' => 6,
      'wordenc' => 7,
      'sounds' => 8
    }.freeze

    # The Jaggrab paths
    # @return [Hash<Regex,String>] the jaggrab paths.
    JAGGRAB_PATHS = {
      /\.pack200$/ => 'runescape.pack200',
      /\.js5$/ => 'runescape.js5',
      /\.pack$/ => 'unpackclass.pack',
      /^crc/ => 'crc',
      /^config/ => 'config',
      /^title/ => 'title',
      /^interface/ => 'interface',
      /^media/ => 'media',
      /^sounds/ => 'sounds',
      /^textures/ => 'textures',
      /^versionlist/ => 'versionlist',
      /^wordenc/ => 'wordenc'
    }.freeze

    # A map of valid connection types
    # @!attribute [r] CONNECTION_TYPES
    # @return [Hash] A map of valid connection types.
    CONNECTION_TYPES = {
      14 => :GAME_LOGIN,
      15 => :GAME_ONDEMAND,
      16 => :GAME_ONLINE,
      18 => :GAME_RECONNECT
    }.freeze

    # A map of login responses to their respective codes.
    # @!attribute [r] LOGIN_RESPONSES
    # @return [Hash<Symbol, Integer>] a map of response codes and symbol keys indicative of their meaning.
    LOGIN_RESPONSES = { RETRY_COUNT: -1,
                        OK: 0,
                        RETRY: 1,
                        SUCCESS: 2,
                        BAD_CREDENTIALS: 3,
                        BANNED_ACCOUNT: 4,
                        CONFLICTING_SESSION: 5,
                        INVALID_REVISION: 6,
                        WORLD_IS_FULL: 7,
                        LOGIN_OFFLINE: 8,
                        TOO_MANY_CONNECTIONS: 9,
                        BAD_SESSION_ID: 10,
                        REJECTED_SESSION: 11,
                        NON_MEMBERS: 12,
                        WORLD_OFFLINE: 13,
                        UPDATE_IN_PROGRESS: 14,
                        TOO_MANY_ATTEMPTS: 16,
                        BAD_POSITION: 17,
                        BAD_LOGIN_SERVER: 20,
                        WORLD_TRANSFER: 21 }.freeze

    autoload :Channel,                              'rune/network/channel'
    autoload :Client,                               'rune/network/client'
    autoload :Gateway,                              'rune/network/gateway'
    autoload :Packet,                               'rune/network/packet'
    autoload :Service,                              'rune/network/service'

    # The Network Service
    # @return [Rune::Network::Service] the Network Service.
    def self.service
      Rune::Network::Service.instance
    end
  end
end



