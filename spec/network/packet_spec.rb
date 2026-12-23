require_relative 'spec_helper'


RSpec.describe Rune::Network::Packet do
  subject { described_class.new(String.new, op_code: 45, type: :FIXED) }

  describe '#new' do
    it 'constructs a new {Packet} backed by a {Rune::Core::Buffer}' do
      stub = described_class.new(JUNK_DATA.call)
      expect(stub.instance_variable_get(:@buffer).class).to eql(Rune::Protocol::Buffer)
    end

    it 'fills the {Packet#buffer} with the passed payload if the payload is a {String} or a {Buffer}' do
      string = JUNK_DATA.call
      stub_message = described_class.new(string)
      expect(stub_message.instance_variable_get(:@buffer).snapshot).to eql(string)

      buffer = Rune::Protocol::Buffer.new(mode: 'rw')
      buffer << string
      stub_message = described_class.new(buffer)
      expect(stub_message.instance_variable_get(:@buffer).snapshot).to eql(string)
    end

    it 'constructs a new {Packet#header} hash with the passed operation code and payload' do
      expect(subject.operation_code).to be(45)
    end
  end

  describe '#pack' do
    subject { described_class.new(JUNK_DATA.call, op_code: rand(0xFF), type: :VARIABLE_SHORT) }

    let(:bin) { subject.pack }

    it 'returns a {String} with binary data to represent the packet' do
      expect(bin.class).to eql(String)
      expect(bin.include?(subject.pack_header)).to eql(true)
    end

    it 'includes the {Packet#payload}' do
      expect(bin.include?(subject.instance_variable_get(:@buffer).snapshot)).to eql(true)
    end
  end

  describe '#length' do
    it 'returns the bytesize of the {Packet#payload}' do
      expect(subject.length).to eql(subject.instance_variable_get(:@buffer).instance_variable_get(:@data).bytesize)
    end
  end

  describe '#operation_code' do
    it 'returns the {Packet#header} operation code' do
      expect(subject.operation_code).to eql(45)
    end
  end

  describe '#parse' do
    it 'should raise a {NotImplementedError}' do
      expect { subject.parse(nil) }.to raise_error(NotImplementedError)
    end
  end

  describe '#pack_header' do
    subject { described_class.new(JUNK_DATA.call, op_code: rand(0xFF), type: :VARIABLE_SHORT) }

    let(:bin) { subject.pack_header }

    it 'includes the {Packet#header} operation code in the packed string' do
      expect(bin.include?([subject.operation_code].pack('C'))).to eql(true)
    end

    it 'includes the {Packet#header} length in the packed string' do
      expect(bin.include?([subject.length].pack('n'))).to eql(true)
    end

    it 'excludes the {Packet#length} if the {Packet#type} is :FIXED' do
      stub_packet = Rune::Network::Packet.new(JUNK_DATA.call, type: :FIXED)
      bin = stub_packet.pack_header
      expect(bin.include?([stub_packet.length].pack('s'))).to eql(false)
    end

    it 'includes the length of the {Packet#payload} in the {Packet#header} if the {Packet#header} type is either :VARIABLE_BYTE, or :VARIABLE_SHORT' do
      expect(bin.include?([subject.length].pack('n'))).to eql(true)

      stub_packet = Rune::Network::Packet.new(JUNK_DATA.call, type: :VARIABLE_BYTE)
      bin = stub_packet.pack_header
      expect(bin.include?([stub_packet.length].pack('c'))).to eql(true)
    end

    it 'excludes the {Packet#header} operation code and {Packet#header} length if the {Packet#header} type is :RAW' do
      stub_packet = Rune::Network::Packet.new(JUNK_DATA.call, type: :RAW)
      bin = stub_packet.pack_header
      packed_header = [stub_packet.operation_code, stub_packet.length].pack('Cn')
      expect(bin.include?(packed_header)).to eql(false)
    end
  end
end
