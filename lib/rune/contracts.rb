require 'dry/validation'

# Rune - A game server written in Ruby targeting the 2006 era (or the 317-377 protocols) of the popular MMORPG, RuneScape.
#
# @title Rune
# @author Patrick W.
# @since 0.1.0
module Rune
  module Contracts
    autoload :ConnectionContract,            'rune/contracts/connection_contract'
    autoload :CredentialsContract,           'rune/contracts/credentials_contract'
    autoload :DataContract,                  'rune/contracts/data_contract'
    autoload :HandshakeContract,             'rune/contracts/handshake_contract'
    autoload :PacketContract,                'rune/contracts/packet_contract'
    autoload :PacketOperationContract,       'rune/contracts/packet_operation_contract'
    autoload :RSAContract,                   'rune/contracts/rsa_contract'

    INSTANCES = {
      connection_contract: Rune::Contracts::ConnectionContract.new,
      credentials_contract: Rune::Contracts::CredentialsContract.new,
      data_contract: Rune::Contracts::DataContract.new,
      handshake_contract: Rune::Contracts::HandshakeContract.new,
      packet_operation_contract: Rune::Contracts::PacketOperationContract.new,
      packet_contract: Rune::Contracts::PacketContract.new,
      rsa_contract: Rune::Contracts::RSAContract.new
    }.freeze

    def self.[](key); INSTANCES[key] end
  end
end

