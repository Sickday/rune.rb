#
module Rune::Network::Providers
  require 'nio'

  # A network server that uses the nio4r library.
  class NioServer
    include Rune::Core::Identifiable
    include Rune::Logger::Logging

    # Constructs a new NIOServer object.
    def initialize(host, port, line)
      @host = host
      @port = port
      @line = line
      @clients = {}

      @socket = TCPServer.new(@host, @port)
      @socket.setsockopt(Socket::SOL_SOCKET, Socket::SO_REUSEADDR, true)
      @socket.setsockopt(Socket::IPPROTO_TCP, Socket::TCP_NODELAY, true)

      @selector = NIO::Selector.new(Rune::Network.service.config.poll.backend)
      @selector.register(@socket, :r).value = -> { accept }

      info "New NIO server listening on #{@host}:#{@port}"
    end

    # Listens for new connections, accepts them, and processes them.
    def listen
      select
      accept
      update
      flush
      reap
    end

    # Checks if the server is closed.
    # @return [Boolean] whether the server is closed.
    def closed?
      @socket.closed? && @selector.closed?
    end

    # Shuts down the server.
    def shutdown
      @selector.deregister(@socket)
      @clients.each_value(&:close)
      info 'Closed NIOServer.'
    ensure
      @socket.close
      @selector.close
      @clients.clear
      GC.start
    end

    private

    # Selects the next ready monitor and invokes its callback.
    # @return [void]
    def select
      @selector.select(Rune::Network.service.config.poll.interval) { |monitor| monitor.value.call }
    end

    # Close and remove any clients that are closing or closed.
    def reap
      @clients.each do |socket, client|
        next unless client.metadata[:stage] == :closing || socket.closed?

        client.close(reason: :reaped)
        @clients.delete(socket)
      end
    end

    # Forces all clients to process their current stage.
    def update
      @clients.each_value(&:update)
    end

    # Flushes all client data to their sockets.
    def flush
      @clients.each_value(&:flush)
    end

    # Accepts as many connections as possible without blocking.
    def accept
      socket = @socket.accept_nonblock(exception: false)
      return unless socket.is_a?(TCPSocket)

      client = Rune::Network::Client.new(socket, @line)
      @clients[socket] = client
      @selector.register(socket, :r).value = lambda do
        client.metadata[:stage] = :ready unless client.closed? || %i[connected login ready].include?(client.metadata[:stage])
      end

      info "Registered new client #{client.signature}"
      accept
    end
  end

  NIOServer = Dry::Container::Namespace.new('server') do
    game_instance = NioServer.new(
      Rune::Network::Service.game_server.host,
      Rune::Network::Service.game_server.port,
      false
    )

    jaggrab_instance = NioServer.new(
      Rune::Network::Service.jaggrab_server.host,
      Rune::Network::Service.jaggrab_server.port,
      true
    )

    register('game.instance', game_instance)
    register('jaggrab.instance', jaggrab_instance)
  end
end


