module Rune::Utils
  # Provides utility methods for converting and validating player usernames.
  class Name
    class << self
      VALID_CHARS = %w{_ a b c d e f g h i j k l m n o p q r s t u v w x y z 0 1 2 3 4 5 6 7 8 9 ! @ # $ % ^ & * ( ) - + = : ; . > < , " [ ] | ? / `}.freeze

      # Fixes capitalization in the username.
      def fix(str)
        return str if str.length < 1

        (0...str.length).each do |i|
          if str[i].chr == "_"
            str[i] = " "
            if i+1 < str.length && str[i+1].chr >= 'a' && str[i+1].chr <= 'z'
              str[i+1] = ((str[i+1].bytes.first + 65) - 97).chr
            end
          end
        end

        if str[0].chr >= 'a' && str[0].chr <= 'z'
          str[0] = ((str[0].bytes.first + 65) - 97).chr
        end

        str
      end

      # Formats the username for display.
      def format_name(str)
        Name.fix(str.gsub(" ", "_"))
      end

      # Formats the username for protocol usage.
      def format_name_protocol(str)
        str.downcase.gsub(" ", "_")
      end

      # Checks whether the username follows the protocol format.
      def valid_name?(str)
        Name.format_name_protocol(str) =~ /^[a-z0-9_]+$/
      end

      # Converts the username into a 64 bit integer.
      def to_hash(name)
        l = 0

        (0...name.length).each do |i|
          c = name[i].chr
          l *= 37
          l += (1  + name[i].bytes.first) - 65 if c >= 'A' and c <= 'Z'
          l += (1  + name[i].bytes.first) - 97 if c >= 'a' and c <= 'z'
          l += (27 + name[i].bytes.first) - 48 if c >= '0' and c <= '9'
        end

        while l % 37 == 0 && l != 0
          l /= 37
        end

        l
      end

      # Converts the 64 bit integer version of the username into a string.
      def from_hash(hash)
        exp64 = 1 << 63
        exp32 = 1 << 31
        hash &= exp64
        str = String.new

        while hash != 0
          k = hash & exp64
          hash = ((hash / 37) & exp64)
          str << VALID_CHARS[(k - hash * 37) & exp32]
        end

        str.reverse
      end
    end
  end
end