module Rune::Cache
  class Bzip2
    BLOCK_MAGIC = 0x314159265359
    END_MAGIC = 0x177245385090
    GROUP_SIZE = 50

    def self.decompress(data) = new(data).decompress

    def initialize(data)
      @data = data
      @position = 0
      @bits = 0
      @bit_count = 0
    end

    def decompress
      output = String.new(encoding: Encoding::BINARY)
      until (magic = read_bits(48)) == END_MAGIC
        raise ArgumentError, 'Not a bzip2 block!' unless magic == BLOCK_MAGIC

        read_block(output)
      end
      output
    end

    private

    def read_bits(count)
      while @bit_count < count
        byte = @data.getbyte(@position) || raise(EOFError, 'Unexpected end of bzip2 data!')
        @bits = (@bits << 8) | byte
        @position += 1
        @bit_count += 8
      end

      @bit_count -= count
      value = @bits >> @bit_count
      @bits &= (1 << @bit_count) - 1
      value
    end

    def read_block(output)
      read_bits(32)
      raise ArgumentError, 'Randomised bzip2 blocks are not supported!' if read_bits(1) == 1

      origin = read_bits(24)
      symbols = read_symbols
      table_count = read_bits(3)
      selectors = read_selectors(read_bits(15), table_count)
      tables = Array.new(table_count) { read_table(symbols.length + 2) }

      write_runs(output, invert_transform(read_bytes(symbols, selectors, tables)), origin)
    end

    def read_symbols
      ranges = read_bits(16)
      (0...16).select { |range| ranges[15 - range] == 1 }.flat_map do |range|
        used = read_bits(16)
        (0...16).select { |bit| used[15 - bit] == 1 }.map { |bit| (range * 16) + bit }
      end
    end

    def read_selectors(count, table_count)
      order = (0...table_count).to_a
      Array.new(count) do
        index = 0
        index += 1 while read_bits(1) == 1
        order.unshift(order.delete_at(index)).first
      end
    end

    def read_table(size)
      length = read_bits(5)
      lengths = Array.new(size) do
        length += read_bits(1).zero? ? 1 : -1 while read_bits(1) == 1
        length
      end

      shortest, longest = lengths.minmax
      limits = Array.new(longest + 1, -1)
      offsets = Array.new(longest + 1, 0)
      sorted = []
      code = 0

      (shortest..longest).each do |bits|
        offsets[bits] = sorted.length - code
        lengths.each_with_index { |other, symbol| sorted << symbol if other == bits }
        code = sorted.length - offsets[bits]
        limits[bits] = code - 1
        code <<= 1
      end

      [shortest, limits, offsets, sorted]
    end

    def read_bytes(symbols, selectors, tables)
      bytes = []
      end_of_block = symbols.length + 1
      run_length = 0
      run_bit = 1

      selectors.each do |selector|
        shortest, limits, offsets, sorted = tables[selector]

        GROUP_SIZE.times do
          bits = shortest
          code = read_bits(bits)
          while code > limits.fetch(bits)
            code = (code << 1) | read_bits(1)
            bits += 1
          end
          symbol = sorted[code + offsets[bits]]

          if symbol < 2
            run_length += run_bit << symbol
            run_bit <<= 1
            next
          end

          if run_length.positive?
            bytes.concat(Array.new(run_length, symbols.first))
            run_length = 0
            run_bit = 1
          end
          return bytes if symbol == end_of_block

          symbols.unshift(symbols.delete_at(symbol - 1))
          bytes << symbols.first
        end
      end

      raise ArgumentError, 'Unterminated bzip2 block!'
    end

    def invert_transform(bytes)
      totals = Array.new(256, 0)
      bytes.each { |byte| totals[byte] += 1 }

      sum = 0
      starts = totals.map { |total| (sum += total) - total }

      bytes.each_index do |index|
        byte = bytes[index] & 0xFF
        bytes[starts[byte]] |= index << 8
        starts[byte] += 1
      end
      bytes
    end

    def write_runs(output, transformed, origin)
      return if transformed.empty?

      position = transformed.fetch(origin) >> 8
      previous = nil
      repeats = 0

      transformed.length.times do
        entry = transformed[position]
        byte = entry & 0xFF
        position = entry >> 8

        if repeats == 4
          output << (previous.chr * byte)
          previous = nil
          repeats = 0
        else
          repeats = byte == previous ? repeats + 1 : 1
          previous = byte
          output << byte
        end
      end
    end
  end
end
