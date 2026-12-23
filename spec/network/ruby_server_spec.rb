require_relative 'spec_helper'
require_relative '../../lib/rune/network/providers/ruby_server'


describe Rune::Network::Providers::RubyServer do


  describe '#initialize' do
    before(:each) do
      @port = rand(32100..32256)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end

    it 'sets the host' do
      expect(@server.instance_variable_get(:@host)).to eq Rune::Network::Service.server.host
    end

    it 'sets the port' do
      expect(@server.instance_variable_get(:@port)).to eq Rune::Network::Service.server.port
    end

    it 'should setup the server socket' do
      expect(@server.instance_variable_get(:@server)).to be_a TCPServer
    end

    it 'should initialize the server with the correct host' do
      expect(@server.instance_variable_get(:@host)).to eq Rune::Network::Service.server.host
    end

    it 'should initialize the server with the correct port' do
      expect(@server.instance_variable_get(:@port)).to eq Rune::Network::Service.server.port
    end
  end

  describe '#closed?' do

    before(:each) do
      @port = rand(3000..3072)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end
    it 'should return false if the server is not closed' do
      expect(@server.closed?).to be false
    end

    it 'should return true if the server is closed' do
      @server.shutdown
      expect(@server.closed?).to be true
    end
  end

  describe '#shutdown' do

    before(:each) do
      @port = rand(3072..4096)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end
    it 'should close the server socket' do
      @server.shutdown
      expect(@server.instance_variable_get(:@server).closed?).to be true
    end

    it 'should close all client sockets' do
      mock_thread = Thread.new do
        TCPSocket.new('localhost', @port)
        TCPSocket.new('localhost', @port)
        TCPSocket.new('localhost', @port)
      end

      mock_thread.join

      @server.send(:accept)
      @server.shutdown
      @server.instance_variable_get(:@clients).each_value do |client|
        expect(client.closed?).to be true
      end

      mock_thread.kill
    end
  end

  describe '#accept' do
    before(:each) do
      @port = rand(4096..5120)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end
    it 'should be private' do
      expect { @server.accept }.to raise_error NoMethodError
      expect { @server.send(:accept) }.not_to raise_error
      expect(@server.private_methods).to include :accept
    end

    it 'should attempt to accept all pending connections' do
      mock_thread = Thread.new do
        [TCPSocket.new('localhost', @port),
         TCPSocket.new('localhost', @port),
         TCPSocket.new('localhost', @port)].each do |sock|
          sock.write_nonblock([14, 0].pack('CC')) # Simulate a connection.
          sleep(1)
        end
      end

      sleep(1)
      mock_thread.join
      @server.send(:accept)
      expect(@server.instance_variable_get(:@clients).size).to eq 3
      mock_thread.kill
    end
  end

  describe '#reap' do
    before(:each) do
      @port = rand(5120..6144)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end
    it 'should be private' do
      expect { @server.reap }.to raise_error NoMethodError
      expect { @server.send(:reap) }.not_to raise_error
      expect(@server.private_methods).to include :reap
    end

    it 'should remove all closed clients' do
      mock_thread = Thread.new do
        [TCPSocket.new('localhost', @port),
         TCPSocket.new('localhost', @port),
         TCPSocket.new('localhost', @port)].each do |sock|
          sock.write_nonblock([14, 0].pack('CC')) # Simulate a connection.
          sleep(1)
        end
      end

      mock_thread.join
      @server.send(:accept)
      @server.instance_variable_get(:@clients).each_value(&:close)

      @server.send(:reap)
      expect(@server.instance_variable_get(:@clients).size).to eq 0
      mock_thread.kill
    end

    it 'should remove any clients that are in the :closing stage' do
      mock_thread = Thread.new do
        [TCPSocket.new('localhost', @port),
         TCPSocket.new('localhost', @port),
         TCPSocket.new('localhost', @port)].each do |sock|
          sock.write_nonblock([14, 0].pack('CC')) # Simulate a connection.
          sleep(1)
        end
      end

      mock_thread.join
      @server.send(:accept)
      @server.instance_variable_get(:@clients).each_value do |client|
        client.instance_variable_get(:@metadata)[:stage] = :closing
      end

      @server.send(:reap)
      expect(@server.instance_variable_get(:@clients).size).to eq 0
      mock_thread.kill
    end
  end

  describe '#flush' do
    before(:each) do
      @port = rand(6144..7168)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end
    it 'should be private' do
      expect { @server.flush }.to raise_error NoMethodError
      expect { @server.send(:flush) }.not_to raise_error
      expect(@server.private_methods).to include :flush
    end

    it 'should flush all client data' do
      mock_thread = Thread.new do
        TCPSocket.new('localhost', @port)
      end
      mock_thread.join

      sleep(1)
      @server.send(:accept)
      client = @server.instance_variable_get(:@clients).values.first
      client.send_data('Hello, world!')
      @server.send(:flush)
      expect(client.instance_variable_get(:@channel).outbox.empty?).to be true
      client.close
      mock_thread.kill
    end
  end

  describe '#update' do
    before(:each) do
      @port = rand(7168..8196)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end
    it 'should be private' do
      expect { @server.process }.to raise_error NoMethodError
      expect { @server.send(:update) }.not_to raise_error
      expect(@server.private_methods).to include(:update)
    end
  end

  describe '#select' do
    before(:each) do
      @port = rand(8196..9220)
      Rune::Network::Service.server.port = @port
      @server = described_class.new
      @thread = Thread.new { @server.listen }
    end

    after(:each) do
      @thread.kill
      @server.shutdown
    end
    it 'calls the accept function when a new connection is available' do
      mock_thread = Thread.new do
        TCPSocket.new('localhost', @port)
      end

      mock_thread.join
      expect(@server).to receive(:accept)
      @server.send(:accept)

      mock_thread.kill
    end

    it "sets the client stage to :ready when data is available on it's socket" do
      mock_thread = Thread.new do
        socket = TCPSocket.new('localhost', @port)
        socket.write([14, 20].pack('CC')) # Simulate an actual initial handshake packet
      end

      mock_thread.join
      sleep(1) # Give the server time to see the connection

      @server.send(:select)
      client = @server.instance_variable_get(:@clients).values.first
      socket = @server.instance_variable_get(:@clients).keys.first
      socket.write('Hello, world!')
      @server.send(:select)
      expect(client.metadata[:stage]).to eq :login
      client.close
      mock_thread.kill
    end
  end
end
