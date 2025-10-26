require_relative 'spec_helper'


RSpec.describe Rune::Protocol::Buffer do
  subject { described_class.new(mode: 'rw') }

  describe '#new' do
    it 'constructs a new <Buffer>.' do
      expect(subject.class).to eql(Rune::Protocol::Buffer)
    end

    it 'injects all functions from <Rune::Network::Readable> when the <Buffer#mode> parameter includes "r"' do
      readable_buffers = rand(0xff).times.inject([]) { _1 << described_class.new(mode: 'r') }
      readable_buffers.each do |buffer|
        expect(buffer.singleton_class.included_modules.include?(Rune::Protocol::Decoding)).to eql(true)
        expect(buffer.singleton_class.included_modules.include?(Rune::Protocol::Encoding)).to eql(false)
      end
    end

    it 'injects all functions from <Rune::Network::Writeable> when the <Buffer#mode> parameter includes "w"' do
      writeable_buffers = rand(0xff).times.inject([]) { _1 << described_class.new(mode: 'w') }
      writeable_buffers.each do |buffer|
        expect(buffer.singleton_class.included_modules.include?(Rune::Protocol::Encoding)).to eql(true)
        expect(buffer.singleton_class.included_modules.include?(Rune::Protocol::Decoding)).to eql(false)
      end
    end

    it 'raises an error if the <Buffer#mode> parameter does not include "r" or "w"' do
      expect { described_class.new(mode: 'sicko') }.to raise_error(StandardError)
    end
  end

  describe '#snapshot' do
    it 'returns a <String> snapshot of the buffer.' do
      sample = JUNK_DATA.call
      subject << sample
      expect(subject.snapshot).to eql(sample)
      expect(subject.snapshot.class).to eql(String)
    end
  end

  describe '#length' do
    it 'returns an <Integer> that is the limit of the buffer.' do
      expect(subject.length.class).to eql(Integer)
      expect(subject.length).to eql(0)
    end
  end

  describe '#empty?' do
    it 'returns a <Boolean> that is true if the buffer is empty, false otherwise.' do
      expect(subject.empty?).to eql(true)
      subject << JUNK_DATA.call
      expect(subject.empty?).to eql(false)
    end
  end

  describe '#<<' do
    it 'adds raw data to the buffer. Flips the buffer if it is readable.' do
      sample = JUNK_DATA.call
      subject << sample
      expect(subject.length).to eql(sample.bytesize)
    end
  end

  describe '#readable?' do
    it 'returns a <Boolean> that is true if the <Buffer> instance is readable, false otherwise.' do
      expect(subject.readable?).to eql(true)
      new = described_class.new(mode: 'w')
      expect(new.readable?).to eql(false)
    end
  end

  describe '#writeable?' do
    it 'returns a <Boolean> that is true if the <Buffer> instance is writeable, false otherwise.' do
      expect(subject.writeable?).to eql(true)
      new = described_class.new(mode: 'r')
      expect(new.writeable?).to eql(false)
    end
  end

  describe '#enable_readable' do
    it 'enables read functions on the buffer instance. Bit Access is disabled by default. Sets the bit position to 0.' do
      expect(subject.singleton_class.included_modules.include?(Rune::Protocol::Decoding)).to eql(true)
      expect(subject.instance_variable_get(:@bit_access)).to eql(false)
      expect(subject.instance_variable_get(:@bit_position)).to eql(0)

      new = described_class.new(mode: 'r')
      expect(new.singleton_class.included_modules.include?(Rune::Protocol::Decoding)).to eql(true)
      expect(new.instance_variable_get(:@bit_access)).to eql(nil)
      expect(new.instance_variable_get(:@bit_position)).to eql(nil)
    end
  end

  describe '#enable_writeable' do
    it 'enables write functions on the buffer instance.' do
      expect(subject.singleton_class.included_modules.include?(Rune::Protocol::Encoding)).to eql(true)
      new = described_class.new(mode: 'w')
      expect(new.singleton_class.included_modules.include?(Rune::Protocol::Encoding)).to eql(true)
    end
  end
end