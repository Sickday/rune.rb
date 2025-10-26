module Rune::Network

  # This code defines a class called Packet that represents a container for structured data sent between a client and server.
  class Packet

    # @!attribute [r] operation_code
    # @return [Integer] the operation code for the packet.
    attr_accessor :operation_code

    # Constructs a new Packet instance.
    # @param type [Symbol] the type of packet.
    # @param op_code [Integer] the operation code for the packet.
    # @param payload [String] the payload for the packet.
    def initialize(payload, op_code: -1, type: :FIXED)
      @type = type
      @operation_code = op_code
      @buffer = Rune::Protocol::BitString.new(payload)
    end

    # Is the buffer empty?
    # @return [Boolean]
    def empty?
      length.zero?
    end

    # Returns the length of the {Packet#buffer}.
    # @return [Integer] the length of the packet.
    def length
      @buffer.length
    end

    # Compiles the {Packet} into a string of binary data.
    # @return [String] binary representation of the packet.
    def pack
      pack_header + @buffer
    end

    # Generates a binary string representation of the {Header} object. The behavior differs depending on the {Packet#type}.
    #
    # Types:
    #  :RAW - An empty header is returned. Raw packets are not required to have a header.
    #  :FIXED - A single unsigned byte for the {Packet#operation_code} is packed into the header. Fixed packets are not required to have a length.
    #  :VARIABLE_SHORT - A single unsigned byte for the {Packet#operation_code} as well as a unsigned short for the {Packet#length} are packed into the header. Variable Short packets are required to have an operation code and length packed into their headers.
    #  :VARIABLE_BYTE - A single unsigned byte for the {Packet#operation_code} as well as a unsigned byte for the {Packet#length} are packed into the header. Variable Byte packets are required to have an operation code and length packed into their headers.
    # @return [String, NilClass] binary representation of the header.
    def pack_header
      case @type
      when :RAW then String.new
      when :FIXED then [@operation_code].pack('C')
      when :VARIABLE_SHORT then [@operation_code, length].pack('Cn') # Variable Short packet lengths fall into the range of a short type and can be packed as such
      when :VARIABLE_BYTE # Variable Byte packet lengths fall into the range of a byte type and can be packed as such
        if length.nonzero? && length.positive?
          [@operation_code, length].pack('Cc')
        elsif length.nonzero? && length.negative?
          @type = :FIXED
          pack_header
        end
      end
    end

    # Writes data to the {Packet#buffer}.
    # @param value [Integer, String, Rune::Protocol::Buffer] the value to write to the buffer.
    # @param type [Symbol] the type of data to write.
    # @param signed [Boolean] is the data signed?
    # @param order [Symbol] the byte order of the data.
    # @param mutation [Symbol] the mutation to apply to the data.
    # @param options [Hash] additional options to pass to the {Rune::Protocol::Buffer#write} method.
    def encode(value, type: :byte, signed: false, order: :BIG, mutation: :STD, options: {})
      @buffer.encode(value, type: type, signed: signed, order: order, mutation: mutation, options: options)
    end

    # Reads data from the {Packet#buffer}.
    # @param type [Symbol] the type of data to read.
    # @param signed [Boolean] is the data signed?
    # @param order [Symbol] the byte order of the data.
    # @param mutation [Symbol] the mutation to apply to the data.
    # @param options [Hash] additional options to pass to the {Rune::Protocol::Buffer#read} method.
    def decode(type: :byte, signed: false, order: :BIG, mutation: :STD, options: {})
      @buffer.decode(type: type, signed: signed, order: order, mutation: mutation, options: options)
    end

    # @abstract parses the packet object.
    def parse(_ctx)
      raise NotImplementedError, "Packet#parse is not implemented for #{self.class.name}!"
    end

    def inspect
      "[OpCode:] #{@operation_code} || [Type:] #{@type} || [Length:] #{length} || [Buffer:] #{@buffer.inspect}"
    end
  end
end


