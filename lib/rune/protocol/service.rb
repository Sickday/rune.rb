module Rune::Protocol
  class Service < Rune::Core::Service

    setting :version, reader: true, default: ENV['TARGET_VERSION']&.to_i || 317

    # Prepares the {Rune::Protocol::Service}.
    def prepare(options)
      super
      # Load Incoming Packets
      Dir["#{File.dirname(__FILE__)}/rs#{config.version}/decoders/*.rb"].each { |file| load(file) }

      # Load Outgoing Packets
      Dir["#{File.dirname(__FILE__)}/rs#{config.version}/encoders/*.rb"].each { |file| load(file) }

      # Import protocol provider
      import Rune::Protocol::Providers.const_get("RS#{config.version}".to_sym)

      info "Loaded #{Rune::Protocol.service['protocol.encoders'].length} packet encoders for #{config.version}"
      info "Loaded #{Rune::Protocol.service['protocol.decoders'].length} packet decoders for #{config.version}"
    end
  end
end


