require_relative 'spec_helper'

RSpec.describe Rune::Patches::IntegerRefinements do
  using Rune::Patches::IntegerRefinements

  describe Integer do
    describe '#nibble' do
      it 'handles overflow for a 4-bit unsigned value' do
        expect(15.nibble).to eq(15)   # within range
        expect(16.nibble).to eq(0)  # overflow
      end
    end

    describe '#byte' do
      it 'handles overflow for an 8-bit signed value' do
        expect(127.byte).to eq(127)    # max value
        expect(128.byte).to eq(-128)   # overflow
      end
    end

    describe '#ubyte' do
      it 'handles overflow for an 8-bit unsigned value' do
        expect(255.ubyte).to eq(255)   # max value
        expect(256.ubyte).to eq(0)     # overflow
      end
    end

    # Continue with similar tests for short, ushort, int, uint, long, ulong
    describe '#ushort' do
      it 'handles overflow for a 16-bit unsigned value' do
        expect(65535.ushort).to eq(65535)   # max value
        expect(65536.ushort).to eq(0)       # overflow
      end
    end

    describe '#short' do
      it 'handles overflow for a 16-bit signed value' do
        expect(32767.short).to eq(32767)    # max value
        expect(32768.short).to eq(-32768)   # overflow
      end
    end

    describe '#uint' do
      it 'handles overflow for a 32-bit unsigned value' do
        expect(4294967295.uint).to eq(4294967295)   # max value
        expect(4294967296.uint).to eq(0)             # overflow
      end
    end

    describe '#int' do
      it 'handles overflow for a 32-bit signed value' do
        expect(2147483647.int).to eq(2147483647)     # max value
        expect(2147483648.int).to eq(-2147483648)    # overflow
      end
    end

    describe '#ulong' do
      it 'handles overflow for a 64-bit unsigned value' do
        expect(18446744073709551615.ulong).to eq(18446744073709551615)   # max value
        expect(18446744073709551616.ulong).to eq(0)                       # overflow
      end
    end

    describe '#long' do
      it 'handles overflow for a 64-bit signed value' do
        expect(9223372036854775807.long).to eq(9223372036854775807)     # max value
        expect(9223372036854775808.long).to eq(-9223372036854775808)    # overflow
      end
    end

    describe '#mutate' do
      it 'mutates the value according to the passed mutation' do
        expect(10.mutate(:STD)).to eql(10)
        expect(10.mutate(:ADD)).to eql(138)
        expect(10.mutate(:NEG)).to eql(-10)
        expect(10.mutate(:SUB)).to eql(-118)
        expect(10.mutate(:sicko)).to eql(10)
      end
    end
  end
end
