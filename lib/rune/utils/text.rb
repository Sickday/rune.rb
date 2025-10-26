module Rune::Utils
  class Text
    class << self
      XLATE_TABLE = [
        ' ', 'e', 't', 'a', 'o', 'i', 'h', 'n', 's', 'r', 'd', 'l', 'u',
        'm', 'w', 'c', 'y', 'f', 'g', 'p', 'b', 'v', 'k', 'x', 'j', 'q',
        'z', '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', ' ', '!',
        '?', '.', ',', ':', ';', '(', ')', '-', '&', '*', '\\', '\'', '@',
        '#', '+', '=', '\243', '$', '%', '"',	'[', ']'
      ]

      def decompress(data, size)
        decode = Array.new(4096, 0)
        idx = 0
        high = -1

        (0...(size * 2)).each do |i|
          val = (data[i / 2] >> (4 - 4 * (i % 2))) & 0xf

          if high == -1
            if val < 13
              decode[idx] = XLATE_TABLE[val].bytes.first & 0xff
              idx += 1
            else
              high = val
            end
          else
            decode[idx] = XLATE_TABLE[((high << 4) + val) - 195].bytes.first & 0xff
            high = -1
            idx += 1
          end
        end

        decode[0...idx].pack("C" * idx)
      end

      def optimize(str)
        end_marker = true

        (0...str.length).each do |i|
          if end_marker && str[i].chr >= 'a' && str[i].chr <= 'z'
            str[i] = (str[i].bytes.first - 0x20).chr
            end_marker = false
          end

          if str[i].chr == "." || str[i].chr == "!" || str[i].chr == "?"
            end_marker = true
          end
        end

        str
      end

      def filter(str)
        valid = str.unpack("C" * str.size).find_all { XLATE_TABLE.include?(_1.chr) }
        valid.pack("C" * valid.size)
      end

      def compress(size, text)
        data = Array.new(size, 0)
        text = text[0...80] if text.size > 80
        text = text.downcase
        carry = -1
        offset = 0

        (0...text.size).each do |i|
          table_idx = XLATE_TABLE.find_index {|e| e == text[i].chr} || 0
          table_idx += 195 if table_idx > 12

          if carry == -1
            if table_idx < 13
              carry = table_idx
            else
              data[offset] = table_idx & 0xff
              offset += 1
            end
          elsif table_idx < 13
            data[offset] = ((carry << 4) + table_idx) & 0xff
            carry = -1
            offset += 1
          else
            data[offset] = ((carry << 4) + (table_idx >> 4)) & 0xff
            carry = table_idx & 0xf
            offset += 1
          end
        end

        if carry != -1
          data[offset] = (carry << 4) & 0xff
          offset += 1
        end

        data
      end

      def repack(size, packet)
        raw_data = packet.read_bytes(size).unpack("C" * size)
        chat_data = (0...size).collect {|i| (raw_data[size - i - 1] - 128) & 0xff }
        unpacked = TextUtils.unpack(chat_data, size)
        unpacked = TextUtils.filter(unpacked)
        unpacked = TextUtils.optimize(unpacked)
        TextUtils.pack(size, unpacked)
      end

      def dump_json(data)
        if RUBY_ENGINE == 'jruby'
          JSON.generate(data)
        else
          Oj.dump(data, mode: :compat)
        end
      end

      def parse_json(data)
        if RUBY_ENGINE == 'jruby'
          JSON.parse(data)
        else
          Oj.load(data)
        end
      end
    end
  end
end