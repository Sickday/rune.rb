# Rune - A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
# @title Rune
# @author Patrick W.
# @since 0.1.0
module Rune
  # The Protocol module contains the protocol-related classes and modules of the Rune.rb framework.
  module Protocol
    # Acceptable byte orders in which multibyte values can be read.
    # @return [Array<Symbol>]
    BYTE_ORDERS = %i[BIG MIDDLE INVERSE_MIDDLE LITTLE].freeze

    # The size of one byte
    # @return [Integer]
    BYTE_SIZE = 8

    # Valid byte mutations
    # @return [Array<Symbol>]
    BYTE_MUTATIONS = %i[ADD NEG SUB STD].freeze

    # Valid types for reading/writing
    # @return [Array<Symbol>]
    RW_TYPES = %i[bits bit byte bytes medium int long reverse_bytes short smart string].freeze

    # Bit masks for bit packing
    # @return [Array<Integer>]
    BIT_MASK_OUT = (0...32).collect { (1 << _1) - 1 }.freeze

    # The possible byte orders for reading/writing 24-bit integers. The integers will only be written in big or middle endian byte order.
    # @return [Hash<Symbol, Array<Integer>>]
    INT24_BYTE_ORDERS = {
      BIG: [0, 1, 2].freeze,
      LITTLE: [2, 1, 0].freeze
    }.freeze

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

    autoload :BitString,            'rune/protocol/bitstring'
    autoload :RubyISAAC,            'rune/protocol/ruby_isaac'
    autoload :Service,              'rune/protocol/service'

    # The Protocol Service
    # @return [Rune::Protocol::Service] the protocol service.
    def self.service
      Rune::Protocol::Service.instance
    end
  end
end
