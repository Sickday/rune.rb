module Rune::Network
  # A Channel is a wrapper around a TCPSocket that provides a buffer for incoming and outgoing data.
  class Channel
    include Rune::Core::Identifiable
    include Rune::Logger::Logging

    include PRNG

    using Rune::Patches::IntegerRefinements
    using Rune::Patches::StringRefinements
    using Rune::Patches::SetRefinements

    # @!attribute [r] inbox
    # @return [Set] the set of incoming packets.
    attr_reader :inbox

    # @!attribute [r] outbox
    # @return [Set] the set of outgoing packets.
    attr_reader :outbox

    # Constructs a new Channel instance.
    def initialize
      @inbox = Set.new
      @outbox = Set.new
      @ciphers = {}
    end

    # @param inbox [Rune::Protocol::RubyISAAC] the inbox cipher
    # @param outbox [Rune::Protocol::RubyISAAC] the outbox cipher
    def init_ciphers(inbox, outbox)
      @ciphers[:inbox] = inbox
      @ciphers[:outbox] = outbox
    end

    # Composes a packet from the specified parameters and sends it to the client.
    # @param packet [Hash] the packet to send.
    # @param client [Rune::Network::Client] the client to send the packet to.
    def write_packet(packet, client)
      packet = build_packet(packet[:type], packet[:data])
      client.send_data(seal(packet))
    end

    # Composes packets from the specified parameters and adds them to the outbox.
    # @param [Array<Hash>] params the parameters used to build the packets.
    def write_packets(params)
      params.each do |parameters|
        @outbox.add(build_packet(parameters[:type], parameters[:data]))
      end
    rescue StandardError => e
      warn "Unable to write packets. Error: #{e.message}\n#{e.backtrace.join("\n")}"
    end

    # Read packets from the buffer and add them to the inbox.
    def read_packets(buffer)
      return if buffer.empty?

      packet, buffer = read_packet(buffer)
      @inbox.add(packet) unless packet.nil?
      read_packets(buffer)
    end

    # Prepares the outbox by
    def prepare_outbox
      payload = @outbox.collect { seal(_1) }
      @outbox.clear
      payload&.join
    end

    # Builds a packet from the specified parameters.
    # @param type [Symbol] the type of packet to build.
    # @param data [String] the data used to build the packet.
    # @return [Rune::Network::Packet] the built packet.
    # @raise [RuntimeError] if the specified packet type is unknown.
    def build_packet(type, data)
      if type == :RAW
        Rune::Network::Packet.new(data, op_code: -1, type: :RAW)
      elsif Rune::Protocol.service['protocol.encoders'].key?(type)
        return Rune::Protocol.service['protocol.encoders'][type].new(data)
      else
        raise "Unable to build unknown packet type: #{type} for protocol: #{Rune::Protocol::Service.version}"
      end
    end

    def seal(packet)
      data = packet.pack
      return data if @ciphers[:outbox].nil? || packet.operation_code == -1

      data.setbyte(0, (data.getbyte(0) + @ciphers[:outbox].rand32) & 0xff)
      data
    end

    private

    # Reads a packet from the specified buffer.
    # @param data [Rune::Protocol::Buffer] the buffer to read from.
    # @return [Array] an array containing the data buffer and the parsed packet.
    def read_packet(data)
      op_code = (data.decode_u8 - @ciphers.fetch(:inbox).rand32) & 0xff
      if Rune::Protocol.service['protocol.packet_lengths'].member?(op_code)
        length = Rune::Protocol.service['protocol.packet_lengths'][op_code]
        is_variable_length = length.negative?
        length = data.decode_u8 if is_variable_length
        packet_validation = Rune::Contracts[:packet_contract].call(operation_code: op_code, length: length)

        if packet_validation.success?
          payload = data.slice!(0, length)
          packet = Rune::Network::Packet.new(payload, op_code: op_code, type: is_variable_length ? :VARIABLE_BYTE : :FIXED)
          packet.singleton_class.include(Rune::Protocol.service['protocol.decoders'][op_code])
          [packet, data]
        else
          error = packet_validation.errors.first
          warn "Packet validation failed: #{error.path.first} #{op_code} #{error.text}."

          [nil, data]
        end
      else
        warn "Unrecognized packet: #{op_code}"
        [nil, data]
      end
    rescue StandardError => e
      error "An error occurred while reading packet: #{e.message}\n#{e.backtrace.join("\n")}"
    end
  end
end

