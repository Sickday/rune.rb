require_relative 'spec_helper'


RSpec.describe Rune::Protocol::Encoding do
  before(:each) { @sample = Rune::Protocol::Buffer.new(mode: 'rw') }
  after(:each) { @sample = nil }

  describe '#encode' do
    before(:each) { @sample = Rune::Protocol::Buffer.new(mode: 'rw') }
    after(:each) { @sample = nil }

    it 'encodes value as bits' do
      @sample.encode(1, type: :bits)
      expect(@sample.length).to eq(1)
    end

    it 'encodes value as bit' do
      @sample.encode(1, type: :bit)
      expect(@sample.length).to eq(1)
    end

    it 'encodes value as byte' do
      @sample.encode(255, type: :byte)

      expect(@sample.length).to eq(1)
      expect(@sample.decode(type: :byte)).to eql(255)
    end

    it 'encodes values as bytes' do
      sample = [1, 2, 3]
      @sample.encode(sample, type: :bytes)

      expect(@sample.length).to eq(sample.length)
      expect(@sample.decode_bytes(sample.length)).to eql(sample)
    end

    it 'encodes value as short' do
      @sample.encode(12_345, type: :short)
      expect(@sample.length).to eq(2)
      expect(@sample.decode_short).to eql(12_345)
    end

    it 'encodes value as int24' do
      @sample.encode(16_777_215, type: :int24)
      expect(@sample.length).to eq(3)
      expect(@sample.decode_int24).to eql(16_777_215)
    end

    it 'encodes value as int' do
      @sample.encode(123_456_789, type: :int, order: :BIG)
      expect(@sample.length).to eq(4)
      expect(@sample.decode_int(order: :BIG)).to eql(123_456_789)
    end

    it 'encodes value as long' do
      @sample.encode(1_234_567_890_123_456_789, type: :long, mutation: :STD, order: :BIG)

      expect(@sample.length).to eq(8)
      expect(@sample.decode_long(mutation: :STD, order: :BIG)).to eql(1_234_567_890_123_456_789)
    end

    it 'encodes value as smart' do
      @sample.encode(1000, type: :smart, signed: false)

      expect(@sample.length).to eq(2)
      expect(@sample.decode_smart(signed: false)).to eql(1000)
    end

    it 'encodes value as string' do
      @sample.encode('hello', type: :string)

      expect(@sample.length).to eq(6)
      expect(@sample.decode(type: :string)).to eql('hello')
    end

    it 'encodes value as reverse_bytes' do
      @sample.encode([1, 2, 3], type: :reverse_bytes)

      expect(@sample.length).to eq(3)
      expect(@sample.decode(type: :reverse_bytes, options: { amount: 3 })).to eql([1, 2, 3])
    end

    it 'raises an error for unrecognized type' do
      expect { @sample.encode(1, type: :unknown) }.to raise_error("Unrecognized encode type! unknown")
    end
  end

  describe '#encode_bits' do
    before(:each) { @sample = Rune::Protocol::Buffer.new(mode: 'rw') }
    after(:each) { @sample = nil }

    it 'encodes a value as bits' do
      @sample.encode_bits(1)
      expect(@sample.length).to eq(1)
    end

    it 'allocates a new byte when the buffer is full' do
      8.times { @sample.encode_bits(1) }
      expect(@sample.length).to eq(1)
      @sample.encode_bits(1)
      expect(@sample.length).to eq(2)
    end
  end

  describe '#encode_bit' do
    it 'encodes a value as bit' do
      @sample.encode_bit(1)
      expect(@sample.length).to eq(1)
    end

    it 'allocates a new byte when the buffer is full' do
      8.times { @sample.encode_bit(1) }
      expect(@sample.length).to eq(1)
      @sample.encode_bit(1)
      expect(@sample.length).to eq(2)
    end
  end

  describe '#encode_byte' do
    it 'encodes a value as byte' do
      @sample.encode_byte(255)
      expect(@sample.length).to eq(1)
    end

    it 'encodes a value as byte with mutation' do
      @sample.encode_byte(255, mutation: :STD)
      expect(@sample.length).to eq(1)
      expect(@sample.decode_byte(mutation: :STD)).to eql(255)

      @sample.encode_byte(128, mutation: :NEG, signed: true)
      expect(@sample.length).to eq(1)
      expect(@sample.decode_byte(mutation: :STD, signed: true)).to eql(-128)


      @sample.encode_byte(108, mutation: :ADD)
      expect(@sample.length).to eq(1)
      expect(@sample.decode_byte(mutation: :SUB)).to eql(108)

      @sample.encode_byte(255, mutation: :SUB)
      expect(@sample.length).to eq(1)
      expect(@sample.decode_byte(mutation: :ADD, signed: true)).to eql(255)
    end
  end

  describe '#encode_bytes' do
    it 'encodes an array of values as bytes' do
      sample = [1, 2, 3]
      @sample.encode_bytes(sample)
      expect(@sample.length).to eq(sample.length)
      expect(@sample.decode_bytes(sample.length)).to eql(sample)
    end

    it 'encodes an array of values as bytes with mutation' do
      sample = [1, 2, 3]
      @sample.encode_bytes(sample, mutation: :ADD)
      expect(@sample.length).to eq(sample.length)
      expect(@sample.decode_bytes(sample.length, mutation: :SUB)).to eql(sample)
    end
  end

  describe '#encode_short' do
    it 'encodes a value as short' do
      @sample.encode_short(12_345)
      expect(@sample.length).to eq(2)
      expect(@sample.decode_short).to eql(12_345)
    end

    it 'encodes a value as short with mutation' do
      @sample.encode_short(12_345, mutation: :ADD)
      expect(@sample.length).to eq(2)
      expect(@sample.decode_short(mutation: :SUB)).to eql(12_345)

      @sample.encode_short(12_345, mutation: :NEG)
      expect(@sample.length).to eq(2)
      expect(@sample.decode_short(mutation: :NEG)).to eql(12_345)

      @sample.encode_short(12_345, signed: true, mutation: :SUB)
      expect(@sample.length).to eq(2)
      expect(@sample.decode_short(mutation: :ADD, signed: true)).to eql(12_345)
    end

    it 'encodes a value as a short :LITTLE or :BIG endianness' do
      @sample.encode_short(12_345, order: :LITTLE)
      expect(@sample.length).to eq(2)
      expect(@sample.decode_short(order: :LITTLE)).to eql(12_345)

      @sample.encode_short(12_345, order: :BIG)
      expect(@sample.length).to eq(2)
      expect(@sample.decode_short(order: :BIG)).to eql(12_345)
    end
  end
end
