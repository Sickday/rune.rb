module Rune::Cache::Providers
  require 'eventmachine'
  require 'socket'

  # An EventMachine-based Update server implementation.
  class UpdateServer
    include Rune::Logger::Logging

    def initialize
      @jaggrab_signature = nil
      @http_signature = nil
      @ondemand_signature = nil

      Signal.trap('INT') { shutdown }
      Signal.trap('TERM') { shutdown }
    end

    def run
      EventMachine.run do
        @jaggrab_signature = EventMachine.start_server(
          Rune::Cache::Service.server.jaggrab_host,
          Rune::Cache::Service.server.jaggrab_port,
          JaggrabConnection
        )

        @http_signature = EventMachine.start_server(
          Rune::Cache::Service.server.http_host,
          Rune::Cache::Service.server.http_port,
          JaggrabConnection
        )

        @ondemand_signature = EventMachine.start_server(
          Rune::Cache::Service.server.ondemand_host,
          Rune::Cache::Service.server.ondemand_port,
          OnDemandConnection
        )

        info "OnDemand (#{Rune::Cache.service.config.version}) server listening on #{Rune::Cache::Service.server.ondemand_host}:#{Rune::Cache::Service.server.ondemand_port}"
        info "JAGGRAB (#{Rune::Cache.service.config.version}) server listening on #{Rune::Cache::Service.server.jaggrab_host}:#{Rune::Cache::Service.server.jaggrab_port}"
        info "HTTP (#{Rune::Cache.service.config.version}) server listening on #{Rune::Cache::Service.server.http_host}:#{Rune::Cache::Service.server.http_port}"
      end
    end

    def shutdown
      puts 'Update server(s) shutting down...'

      [
        @jaggrab_signature,
        @http_signature,
        @ondemand_signature
      ].each { |sig| EventMachine.stop_server(sig) }
      EventMachine.stop if EventMachine.reactor_running?
    end
  end

  # Encapsulates a EventMachine-based JAGGRAB connection.
  class JaggrabConnection < EventMachine::Connection
    include EventMachine::Protocols::LineText2

    include Rune::Core::Identifiable
    include Rune::Logger::Logging

    attr_reader :ip

    def post_init
      _, @ip = Socket.unpack_sockaddr_in(get_peername)
      info "(#{@ip}) New JAGGRAB connection"
      super
    end

    def receive_line(line)
      line = line.strip
      return unless line =~ %r{^JAGGRAB /(.*)$}

      path = fix_path(::Regexp.last_match(1))
      info "(#{@ip}) Serving '#{path}' for #{Rune::Cache.service.config.version} via JAGGRAB"

      if path == 'crc'
        crc_table = Rune::Cache.service['cache.file_system'].get_crc_table
        send_data(crc_table)
      elsif Rune::Network::JAGGRAB_INDICIES.include?(path)
        index = Rune::Network::JAGGRAB_INDICIES[path]
        file_descriptor = Rune::Cache::FileDescriptor.new(0, index)
        send_data(Rune::Cache.service['cache.file_system'].get_file(file_descriptor))
      end
    end

    def fix_path(path)
      match = Rune::Network::JAGGRAB_PATHS.find {|k, _| path =~ k }
      match ? match[1] : path
    end
  end

  class OnDemandConnection < EventMachine::Connection
    include Rune::Core::Identifiable
    include Rune::Logger::Logging

    using Rune::Patches::StringRefinements
    using Rune::Patches::IntegerRefinements

    attr_reader :ip

    def post_init
      _, @ip = Socket.unpack_sockaddr_in(get_peername)
      @acknowledged = false
      info "(#{@ip}) New OnDemand connection."
      super
    end

    def receive_data(data)
      if @acknowledged
        process_ondemand(data)
      else
        request_type = data.decode_u8
        if Rune::Network::CONNECTION_TYPES[request_type] == :GAME_ONDEMAND
          info "(#{@ip}) Accepting OnDemand requests"
          send_data 0.encode_u64be
          @acknowledged = true
        else
          warn "(#{@ip}) Unknown session request. Disconnecting."
          close_connection
        end
      end
    rescue StandardError => e
      warn "(#{@ip}) encountered an error while decoding ondemand request: #{e.message}", e.backtrace[0..1].join("\n")
    end

    private

    def process_ondemand(buffer)
      cache_id = buffer.decode_u8
      file_id = buffer.decode_u16be
      _priority = buffer.decode_u8

      file_descriptor = Rune::Cache::FileDescriptor.new(cache_id + 1, file_id)
      data = Rune::Cache.service['cache.file_system'].get_file(file_descriptor)
      total_size = data.size
      rounded_size = total_size
      rounded_size += 1 while rounded_size % 500 != 0
      blocks = rounded_size / 500
      sent_bytes = 0

      blocks.times do |i|
        block_size = total_size - sent_bytes
        block_size = 500 if block_size > 500

        buff = String.new
        buff << cache_id.encode_u8
        buff << file_id.encode_u16be
        buff << total_size.encode_u16be
        buff << i.encode_u8
        buff << data.slice(sent_bytes, block_size)

        sent_bytes += block_size
        send_data(buff)
      end
    end
  end

  EventMachineCacheServer = Dry::Container::Namespace.new('cache.server') do
    register('instance', UpdateServer.new)
  end
end
