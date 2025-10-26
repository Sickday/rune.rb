module Rune::Network::Providers
  require 'socket'
  
  # A network server that uses the ruby standard library.
  class RubyServer
    include Rune::Core::Identifiable
    include Rune::Logger::Logging

    # Constructs a new RubyServer instance.
    def initialize
      @host = Rune::Network::Service.server.host
      @port = Rune::Network::Service.server.port
      @server = TCPServer.new(@host, @port)
      @server.setsockopt(Socket::SOL_SOCKET, Socket::SO_REUSEADDR, true)
      @clients = {}
      info "RubyServer started on #{@host}:#{@port}"
    end

    # Listens for new connections, accepts them, and processes them, then flushes the all pending client data.
    def listen
      return if closed?

      select
      update
      flush
      reap
    end

    # Checks if the server is closed.
    # @return [Boolean] whether the server is closed.
    def closed?
      @server.closed?
    end

    # Shuts down the server.
    def shutdown
      @server.close
      @clients.each_value(&:close)
    ensure
      @clients.clear
      GC.start
    end

    private

    # Close and remove any clients that are closing or closed.
    def reap
      @clients.each do |socket, client|
        next unless client.closed? || socket.closed?

        client.close(reason: :reaped)
        @clients.delete(socket)
      end
    end

    # Accept all pending connections.
    def accept
      socket = @server.accept_nonblock(exception: false)
      return unless socket.is_a?(TCPSocket)

      @clients[socket] = Rune::Network::Client.new(socket)
      accept
    end

    # Flush all pending client data to the client socket.
    def flush
      @clients.each_value(&:flush)
    end

    # Process all pending client data.
    def update
      @clients.each_value do |client|
        next if client.closed?

        client.update
      end
    end

    # Select IO objects that have data ready to be read.
    # @return [NilClass]
    def select
      server_ready = IO.select([@server], nil, nil, Rune::Network::Service.poll.interval)
      accept unless server_ready.nil? || server_ready.empty?
      readable_clients, = IO.select(@clients.keys.reject(&:closed?), nil, nil, Rune::Network::Service.poll.interval)
      return if readable_clients.nil? || readable_clients.empty?

      readable_clients.each do |socket|
        next if @clients[socket].closed? || socket.nil?

        @clients[socket].receive_data
        next if %i[connected login ondemand ready].include?(@clients[socket].metadata[:stage])

        @clients[socket].metadata[:stage] = :ready
      end
    rescue StandardError => e
      error "An error occurred while selecting IO objects: #{e.message}", e.backtrace[0..1].join("\n")
    end
  end

  PureRubyServer = Dry::Container::Namespace.new('server') do
    register('instance', Rune::Network::Providers::RubyServer.new)
  end
end

