require_relative 'spec_helper'
require_relative '../../lib/rune/network/providers/ruby_server'

RSpec.describe Rune::Network::Client do

  before(:each) do
    Rune::Network::Service.server.port = rand(1024..65_535)
    @server ||= Rune::Network::Providers::RubyServer.new
    @client = Rune::Network::Client.new(TCPSocket.new('localhost', @server.instance_variable_get(:@port)))
  end

  describe '#initialize' do
    it 'should create a new internal buffer' do
      expect(@client.instance_variable_get(:@buffer)).to be_a(Rune::Protocol::Buffer)
    end

    it 'should construct a new Rune::Network::Channel object' do
      expect(@client.instance_variable_get(:@channel)).to be_a(Rune::Network::Channel)
    end

    it 'should construct a Client#socket instance variable' do
      expect(@client.instance_variable_get(:@socket)).to be_a(TCPSocket)
    end

    it 'should set the stage to :connected' do
      expect(@client.instance_variable_get(:@metadata)[:stage]).to eq(:connected)
    end

    it 'should set the duration to a Hash with :start and :time keys' do
      expect(@client.instance_variable_get(:@metadata)[:duration]).to be_a(Hash)
      expect(@client.instance_variable_get(:@metadata)[:duration]).to include(:start, :time)
    end
  end

  describe '#process' do
    it 'should return if the client is closed' do
      allow(@client).to receive(:closed?).and_return(true)
      expect(@client).to_not receive(:read_from_socket)
      @client.update
    end

    it 'should call Client#receive_data if the stage is :ready' do
      @client.metadata[:stage] = :ready
      expect(@client).to receive(:receive_data)
      @client.update
    end
  end

  describe '#send_data' do
    it 'should call #write_nonblock on the @socket' do
      expect(@client.instance_variable_get(:@socket)).to receive(:write_nonblock)
      @client.send_data('test')
    end

    it 'should rescue IOError and call #close with :io_error' do
      expect(@client).to receive(:close).with(reason: :io_error)
      allow(@client.instance_variable_get(:@socket)).to receive(:write_nonblock).and_raise(IOError)
      @client.send_data('test')
    end

    it 'should rescue Errno::ECONNRESET and call #close with :connection_reset' do
      expect(@client).to receive(:close).with(reason: :connection_reset)
      allow(@client.instance_variable_get(:@socket)).to receive(:write_nonblock).and_raise(Errno::ECONNRESET)
      @client.send_data('test')
    end
  end

  describe '#flush' do
    it 'should call #send_data with the packed payload' do
      rand(1..10).times { @client.instance_variable_get(:@channel).instance_variable_get(:@outbox).add(Rune::Network::Packet.new('test',op_code: 0, type: :FIXED)) }
      expect(@client).to receive(:send_data)
      @client.flush
    end

    it 'should prepare the outbox of the Client#channel if the outbox has messages' do
      rand(1..10).times { @client.instance_variable_get(:@channel).instance_variable_get(:@outbox).add(Rune::Network::Packet.new('test', op_code: 0, type: :FIXED)) }
      expect(@client.instance_variable_get(:@channel)).to receive(:prepare_outbox)
      @client.flush
    end

    it 'should not prepare the outbox of the Client#channel if the outbox is empty' do
      expect(@client.instance_variable_get(:@channel)).to_not receive(:prepare_outbox)
      @client.flush
    end
  end

  describe '#closed?' do
    it 'should return true if the Client#channel is closed' do
      allow(@client.instance_variable_get(:@socket)).to receive(:closed?).and_return(true)
      expect(@client.closed?).to be true
    end

    it 'should return true if the Client#metadata[:closed] is true' do
      @client.instance_variable_get(:@metadata)[:closed] = true
      expect(@client.closed?).to be true
    end

    it 'should return false if the Client#metadata[:closed] is false and the socket is not closed' do
      @client.instance_variable_get(:@metadata)[:closed] = false
      allow(@client.instance_variable_get(:@socket)).to receive(:closed?).and_return(false)
      expect(@client.closed?).to be false
    end

    it 'should return true if the Client#metadata[:closed] is false and the socket is closed' do
      @client.instance_variable_get(:@metadata)[:closed] = false
      allow(@client.instance_variable_get(:@socket)).to receive(:closed?).and_return(true)
      expect(@client.closed?).to be true
    end

    it 'should return true if the Client#metadata[:closed] is true and the socket is closed' do
      @client.instance_variable_get(:@metadata)[:closed] = true
      allow(@client.instance_variable_get(:@socket)).to receive(:closed?).and_return(true)
      expect(@client.closed?).to be true
    end

    it 'should return false if the Client#socket is not closed' do
      allow(@client.instance_variable_get(:@channel)).to receive(:closed?).and_return(false)
      expect(@client.closed?).to be false
    end

    it 'should return true if the Client#metadata[:stage] is :logged_out' do
      @client.instance_variable_get(:@metadata)[:stage] = :logged_out
      expect(@client.closed?).to be true
    end

    it 'should return false if the Client#metadata[:stage] is not :logged_out and the Client#channel is not closed' do
      @client.instance_variable_get(:@metadata)[:stage] = :ready
      allow(@client.instance_variable_get(:@socket)).to receive(:closed?).and_return(false)
      expect(@client.closed?).to be false
    end

    it 'should return true if the value of Client#metadata[:closed] is true' do
      @client.instance_variable_get(:@metadata)[:closed] = true
      expect(@client.closed?).to be true
    end

    it 'should return false if the value of Client#metadata[:closed] is false, the Client#stage is not :logged_out, and the Client#channel is not closed' do
      @client.instance_variable_get(:@metadata)[:closed] = false
      @client.instance_variable_get(:@metadata)[:stage] = :ready
      allow(@client.instance_variable_get(:@socket)).to receive(:closed?).and_return(false)
      expect(@client.closed?).to be false
    end
  end

  describe '#receive_data' do
    it 'should call #read_nonblock on the Client#socket' do
      expect(@client.instance_variable_get(:@socket)).to receive(:read_nonblock)
      @client.receive_data
    end

    it 'should rescue Errno::ECONNRESET and call #close with :connection_reset' do
      expect(@client).to receive(:close).with(reason: :connection_reset)
      allow(@client.instance_variable_get(:@socket)).to receive(:read_nonblock).and_raise(Errno::ECONNRESET)
      @client.receive_data
    end

    it 'should rescue Errno::EAGAIN and return' do
      allow(@client.instance_variable_get(:@socket)).to receive(:read_nonblock).and_raise(Errno::EAGAIN)
      expect { @client.receive_data }.to raise_error Errno::EAGAIN
    end

    it 'should rescue Errno::EWOULDBLOCK and return' do
      allow(@client.instance_variable_get(:@socket)).to receive(:read_nonblock).and_raise(Errno::EWOULDBLOCK)
      expect { @client.receive_data }.to raise_error Errno::EWOULDBLOCK
    end
  end

  describe '#disconnect' do
    it 'should set the Client#metadata[:stage] to :logged_out' do
      @client.disconnect
      expect(@client.instance_variable_get(:@metadata)[:stage]).to eq(:logged_out)
    end

    it 'should set the value of Client#metadata[:closed] to true' do
      @client.disconnect
      expect(@client.instance_variable_get(:@metadata)[:closed]).to be true
    end

    it 'should close the Client#socket' do
      expect(@client.instance_variable_get(:@socket)).to receive(:close)
      @client.disconnect
    end

    it 'should flush the Client#channel if the flush_outbox: parameter is true' do
      expect(@client).to receive(:flush)
      @client.disconnect(flush_outbox: true)
    end

    it 'should not flush the Client#channel if the flush_outbox: parameter is false' do
      expect(@client).not_to receive(:flush)

      @client.disconnect(flush_outbox: false)
    end
  end
end
