module Rune::Network
  # A Client object encapsulates a connected TCPSocket object and provides functions for interacting with it.
  class Client
    include Rune::Core::Identifiable
    include Rune::Logger::Logging
    include PRNG unless RUBY_ENGINE == 'jruby'

    using Rune::Patches::IntegerRefinements
    using Rune::Patches::StringRefinements

    # @!attribute [r] stage
    # @return [Symbol] the current stage.
    attr_accessor :stage

    # @!attribute [r] channel
    # @return [Rune::Network::Channel] the channel associated with this client.
    attr_reader :channel

    # @!attribute [r] ciphers
    # @return [Hash<Symbol, Rune::Core::RubyISAAC>] the inbound and outbound ciphers
    attr_reader :ciphers

    # @!attribute [r] buffer
    # @return [Components::Network::Buffer] the buffer associated with this client.
    attr_reader :buffer

    # @!attribute [r] metadata
    # @return [Hash] the metadata associated with this client.
    attr_reader :metadata

    attr_reader :socket

    SessionKey = Struct.new(:client_chunk, :server_chunk) do

      def read_chunks(buffer)
        seed = 4.times.reduce([]) { _1 << buffer.decode_u32be }
        self.client_chunk = seed[0..1]
        self.server_chunk = seed[2..3]
        self
      end

      def raw_key
        server_chunk
          .pack('NN')
          .unpack1('q')
      end

      def session_chunks
        client_chunk + server_chunk
      end
    end

    # Constructs a new Client instance.
    # @param socket [TCPSocket] the socket to bind to the client.
    def initialize(socket, line)
      @socket = socket
      @socket.setsockopt(Socket::IPPROTO_TCP, Socket::TCP_NODELAY, true)
      @buffer = String.new
      @channel = Rune::Network::Channel.new
      @ciphers = {}
      @metadata = {
        ip: @socket.peeraddr[3],
        port: @socket.peeraddr[1],
        idle: nil,
        stage: line ? :jaggrab : :connected,
        duration: {
          start: Time.now,
          time: Process.clock_gettime(Process::CLOCK_MONOTONIC)
        },
        closed: false,
        session: {
          id: rand(1 << 32)
        }
      }
    ensure
      info "#{signature} connected."
    end

    # Update the Client state.
    def update
      closed? ? return : receive_data
      update_client
    rescue SocketError => e
      error "(#{signature}) A socket error occurred while updating client! #{e.message}"
      error "(#{signature}) #{e.backtrace&.join("\n")}"
      disconnect(reason: :io_error)
    rescue StandardError => e
      error "(#{signature}) An error occurred while updating the client! #{e.message}"
      error "(#{signature}) #{e.backtrace&.join("\n")}"
    end

    def write(params)
      if params.is_a?(Array)
        @channel.write_packets(params)
      else
        @channel.write_packet(params, self)
      end
    end

    # Writes data directly to the socket in a non-blocking manner. Errors are propagated to the caller.
    # @param data [String] the data to write to the socket.
    def send_data(data)
      @socket.write_nonblock(data)
    rescue IO::EAGAINWaitWritable
      retry
    rescue IOError
      close(reason: :io_error)
    rescue Errno::ECONNRESET, Errno::EPIPE
      close(reason: :connection_reset)
    end

    def receive_data
      @socket.read_nonblock(0x1000, @buffer, exception: true)
    rescue IO::WaitReadable
      nil
    rescue IOError
      close(reason: :io_error)
    rescue Errno::ECONNRESET, Errno::EPIPE
      close(reason: :connection_reset)
    end

    def process_lines(lines = read_buffer_lines)
      line = lines.first
      return unless line =~ %r{^JAGGRAB /(.*)$}

      path = fix_path(::Regexp.last_match(1))
      info "(#{@metadata[:ip]}) Serving '#{path}' for #{Rune::Cache.service.config.version} via JAGGRAB"

      if path == 'crc'
        crc_table = Rune::Cache.service['cache.file_system'].get_crc_table
        send_data(crc_table)
      elsif Rune::Network::JAGGRAB_INDICIES.include?(path)
        index = Rune::Network::JAGGRAB_INDICIES[path]
        file_descriptor = Rune::Cache::FileDescriptor.new(0, index)
        send_data(Rune::Cache.service['cache.file_system'].get_file(file_descriptor))
      end

      process_lines(lines[1..-1]) unless lines.empty?
    end

    def fix_path(path)
      match = Rune::Network::JAGGRAB_PATHS.find { |k, _| path =~ k }
      match ? match[1] : path
    end

    # Flushes all outbound data to the client's socket.
    def flush
      return if @channel.outbox.empty?

      send_data(@channel.prepare_outbox)
    end

    # Is the Client closed?
    # @return [Boolean]
    def closed?
      @metadata[:closed] || @socket.closed? || %i[reaped closed io_error logged_out].include?(@metadata[:stage])
    end

    # Disconnects the client. Its socket is closed, and it's stage is set to :logged_out
    # @param reason [Symbol] the reason for the disconnect. Exclusively used for logging purposes.
    def disconnect(reason: :manual)
      return if closed?

      case reason
      when :logout then info "(#{@metadata[:ip]}) logged out."
      when :login then info "(#{@metadata[:ip]}) disconnected due to an error during login."
      when :full then info "(#{@metadata[:ip]}) disconnected due to a full world service."
      when :authentication then warn "(#{@metadata[:ip]}) disconnected during authentication."
      when :io_error then warn "(#{@metadata[:ip]}) disconnected due to IO error."
      when :handshake then warn "(#{@metadata[:ip]}) disconnected during handshake."
      when :manual then warn "(#{@metadata[:ip]}) forcefully closed by Server. This is typically caused by a closed socket."
      when :peer then warn "(#{@metadata[:ip]}) forcefully closed by peer. This could be ECONNABORTED or ECONNRESET."
      when :idle then info "(#{@metadata[:ip]}) idled for too long."
      when :reaped then debug "(#{@metadata[:ip]}) reaped."
      else warn "(#{@metadata[:ip]}) disconnected for reason: #{reason}"
      end

      write_logout
      @metadata[:stage] = :logged_out
    ensure
      @socket.close
      @metadata[:closed] = true
    end

    alias close disconnect

    # The current up-time for the client.
    # @param formatted [Boolean] format the time?
    def up_time(formatted: true)
      up = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - @metadata[:duration][:time]).round(3).to_i
      formatted ? up.to_ftime : up
    end

    def inspect
      info "[SIGNATURE:] #{signature} || [IP:] #{@metadata[:ip]} || [UP:] #{up_time} || [STAGE:] #{@metadata[:stage]}"
    end

    def use_context(context)
      @context = context
      @metadata[:stage] = :ready
    end

    # Handles idle behavior for the client.
    def idle
      if @metadata[:idle].nil?
        @metadata[:stage] = :idle
        @metadata[:idle] = Time.now
        warn "(#{@metadata[:ip]}) is idle."
      else
        return unless Time.now - @metadata[:idle] >= Rune::Network.service.config.login.idle_threshold

        warn "(#{@metadata[:ip]}) has exceeded the idle threshold."
        disconnect(reason: :idle)
      end
    end

    # Decodes the initial connection packet received from a client.
    # @param buffer [Rune::Protocol::Buffer] the buffer decode.
    def decode_connection(buffer)
      type = buffer.decode_u8
      validation = Rune::Contracts[:connection_contract].call(connection_type: type)

      if validation.success?
        case Rune::Network::CONNECTION_TYPES[type]
        when :GAME_ONLINE
          send_data(0.encode_u8) # This is used for things that may inquire the current online count of the players. 0 should be replaced with something like Rune['world.player_count']
          disconnect(reason: :handshake)
        when :GAME_ONDEMAND
          send_data(0.encode_u64be)
          @metadata[:stage] = :on_demand
        when :GAME_LOGIN, :GAME_RECONNECT
          info "(#{@metadata[:ip]}) Login Request"

          response = 0.encode_u64be
          response << Rune::Network::LOGIN_RESPONSES[:OK].encode_u8
          response << @metadata[:session][:id].encode_i64be

          send_data(response)
          @metadata[:name_hash] = buffer.decode_u8
          @metadata[:stage] = :login
        else
          raise "(#{@metadata[:ip]}) Unknown connection type: #{type}."
        end
      else
        warn "(#{@metadata[:ip]}) encountered a validation error while decoding login: #{validation.errors.to_h}"
        disconnect(reason: :handshake)
      end
    end

    # Decodes a login request from a client.
    # @param client [Components::Network::Client] the client that will decode the request.
    def decode_login(buffer)
      handshake = {
        handshake_type: buffer.decode_u8,
        handshake_size: buffer.decode_u8,
        magic: buffer.decode_u8,
        revision: buffer.decode_u16be, # @todo: change this to revision
        low_memory: buffer.decode_u8.positive?,
        crc: 9.times.inject([]) { |arr| arr << buffer.decode_u32be },
      }

      handshake_result = Rune::Contracts[:handshake_contract].call(handshake)

      if handshake_result.success?
        _ten = buffer.decode_u8
        @metadata[:session][:key] = SessionKey.new.read_chunks(buffer)
        @metadata[:session][:uid] = buffer.decode_u32be
        @metadata[:session][:username] = buffer.decode_tstring.downcase
        @metadata[:session][:password] = buffer.decode_tstring.downcase
        @metadata[:session][:name_hash] = Rune::Utils::Name.to_hash(@metadata[:session][:username])

        if @metadata[:session][:username].empty? || @metadata[:session][:password].empty?
          send_data(Rune::Network::LOGIN_RESPONSES[:BAD_CREDENTIALS].encode_u8)
          disconnect(reason: :handshake)
          warn "(#{@metadata[:ip]}) encountered a validation error while decoding login: Username or password was empty."
          return
        end

        credential_validation = Rune::Contracts[:credentials_contract].call(
          username: @metadata[:session][:username],
          password: @metadata[:session][:password]
        )

        if credential_validation.success?
          if RUBY_ENGINE == 'jruby'
            inbox_cipher = RubyISAAC.new(@metadata[:session][:key].session_chunks.collect { _1 })
            outbox_cipher = RubyISAAC.new(@metadata[:session][:key].session_chunks.collect { (_1 + 50) })
          else
            inbox_cipher = ISAAC.new
            inbox_seed = @metadata[:session][:key].session_chunks.collect { _1 }
            outbox_cipher = ISAAC.new
            outbox_seed = @metadata[:session][:key].session_chunks.collect { (_1 + 50) }

            inbox_cipher.srand(inbox_seed)
            outbox_cipher.srand(outbox_seed)
          end

          @channel.init_ciphers(inbox_cipher, outbox_cipher)
          info "(#{@metadata[:ip]}) Creating context for #{@metadata[:session][:username]}"
          Rune::Game.service['game.world'].receive(self)
        else
          error = credential_validation.errors.first
          send_data([error.meta[:code]].pack('C'))
          disconnect(reason: :handshake)

          warn "(#{@metadata[:ip]}) encountered a validation error while decoding login: #{error.path.first} #{error.text}"
        end
      else
        error_no = handshake_result.errors.first.meta[:code]
        send_data(error_no.encode_u8)
        disconnect(reason: :handshake)

        warn "(#{@metadata[:ip]}) encountered a validation error while decoding login: #{handshake_result.errors.first.path.first} #{handshake_result.errors.first.text}"
      end
    rescue StandardError => e
      disconnect(reason: :handshake)

      warn "(#{@metadata[:ip]}) encountered an error while decoding login: #{e.inspect}"
      warn "(#{@metadata[:ip]}) #{e.backtrace.join("\n")}"
    end

    private

    def write_logout
      return if @socket.closed?

      @socket.write_nonblock(@channel.build_packet(:Logout, nil).pack)
    rescue IO::EAGAINWaitWritable, Errno::ECONNRESET, Errno::EPIPE
      debug "Socket closed before logout could be written."
    end

    def read_buffer_lines
      @buffer.lines.delete_if { _1 == "\n" }
    end

    def update_client
      case @metadata[:stage]
      when :connected then decode_connection(@buffer) unless @buffer.empty?
      when :login then decode_login(@buffer) unless @buffer.empty?
      when :on_demand then process_ondemand unless @buffer.empty?
      when :jaggrab then process_lines unless @buffer.empty?
      when :ready
        @channel.read_packets(@buffer)
        @channel.inbox.each { _1.decode(@context) }
        @channel.inbox.clear
      when :idle then idle
      else
        disconnect
      end
    end

    def process_ondemand
      cache_id = @buffer.decode_u8
      file_id = @buffer.decode_u16be
      _priority = @buffer.decode_u8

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
end

