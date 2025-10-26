module Rune::Protocol
  class BitString < String
    using Rune::Patches::IntegerRefinements

    def initialize(string = nil, **opts)
      @bit_position = 0
      super(string.nil? ? "" : string, **opts)
    end

    def encode_bit(bool)
      self.encode_bits(bool ? 1 : 0, 1)
    end
    def encode_bits(value, amount)
      byte_pos = @bit_position >> 3
      bit_offset = 8 - (@bit_position & 7)
      @bit_position += amount

      while amount > bit_offset
        self[byte_pos] = [0].pack('c') if self[byte_pos].nil?
        self[byte_pos] = [(self[byte_pos].unpack1('c') & ~Rune::Protocol::BIT_MASK_OUT[bit_offset])].pack('c')
        self[byte_pos] = [(self[byte_pos].unpack1('c') | (value >> (amount - bit_offset)) & Rune::Protocol::BIT_MASK_OUT[bit_offset])].pack('c')
        byte_pos += 1
        amount -= bit_offset
        bit_offset = 8
      end

      self[byte_pos] = [0].pack('c') if self[byte_pos].nil?

      if amount == bit_offset
        self[byte_pos] = [(self[byte_pos].unpack1('c') & ~Rune::Protocol::BIT_MASK_OUT[bit_offset])].pack('c')
        self[byte_pos] = [(self[byte_pos].unpack1('c') | (value & Rune::Protocol::BIT_MASK_OUT[bit_offset]))].pack('c')
      else
        self[byte_pos] = [(self[byte_pos].unpack1('c') & ~(Rune::Protocol::BIT_MASK_OUT[amount] << (bit_offset - amount)))].pack('c')
        self[byte_pos] = [(self[byte_pos].unpack1('c') | ((value & Rune::Protocol::BIT_MASK_OUT[amount]) << (bit_offset - amount)))].pack('c')
      end
    end

    def finish_bits
      (@bit_position + 7) / 8
    end
  end
end