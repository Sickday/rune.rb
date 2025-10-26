module Rune::Protocol::Providers
  RS377 = Dry::Container::Namespace.new('protocol') do

    # Registers a map of incoming packet Operation Codes to their respective packet classes.
    register('decoders', {}.tap do |map|
      Rune::Protocol::Decoders.constants.each do |const|
        next unless Rune::Protocol::Decoders.const_get(const).public_instance_methods.include?(:decode)
        next unless Rune::Protocol::Decoders.const_get(const).const_defined?(:OPERATION_CODES)

        klass = Rune::Protocol::Decoders.const_get(const)
        klass::OPERATION_CODES.each { |code| map[code] = klass }
      end
    end)

    # Registers a map of outgoing packet classes to their respective Operation Codes.
    register('encoders', {}.tap do |map|
      Rune::Protocol::Encoders.constants.each do |const|
        klass = Rune::Protocol::Encoders.const_get(const)
        map[const] = klass
      end
    end)

    # A map of packet opcodes to their expected payload sizes.
    # @return [Hash{Integer => Integer}] a map of packet opcodes to their expected payload sizes.
    register('packet_lengths') do
      { 0 => 0, 1 => 12, 2 => 0, 3 => 6, 4 => 6, 5 => 0, 6 => 0, 7 => 0, 8 => 2, 9 => 0, 10 => 0,
        11 => 0, 12 => 0, 13 => 2, 14 => 0, 15 => 0, 16 => 0, 17 => 0, 18 => 0, 19 => 4, 20 => 0,
        21 => 0, 22 => 2, 23 => 0, 24 => 6, 25 => 0, 26 => 0, 27 => 0, 28 => -1, 29 => 0, 30 => 0,
        31 => 4, 32 => 0, 33 => 0, 34 => 0, 35 => 0, 36 => 8, 37 => 0, 38 => 0, 39 => 0, 40 => 0,
        41 => 0, 42 => 2, 43 => 0, 44 => 0, 45 => 2, 46 => 0, 47 => 0, 48 => 0, 49 => -1, 50 => 6,
        51 => 0, 52 => 0, 53 => 0, 54 => 6, 55 => 6, 56 => -1, 57 => 8, 58 => 0, 59 => 0, 60 => 0,
        61 => 0, 62 => 0, 63 => 0, 64 => 0, 65 => 0, 66 => 0, 67 => 2, 68 => 0, 69 => 0, 70 => 0,
        71 => 6, 72 => 0, 73 => 0, 74 => 0, 75 => 4, 76 => 0, 77 => 6, 78 => 4, 79 => 2, 80 => 2,
        81 => 0, 82 => 0, 83 => 8, 84 => 0, 85 => 0, 86 => 0, 87 => 0, 88 => 0, 89 => 0, 90 => 0,
        91 => 6, 92 => 0, 93 => 0, 94 => 0, 95 => 4, 96 => 0, 97 => 0, 98 => 0, 99 => 0, 100 => 6,
        101 => 0, 102 => 0, 103 => 0, 104 => 4, 105 => 0, 106 => 0, 107 => 0, 108 => 0, 109 => 0, 110 => 0,
        111 => 0, 112 => 2, 113 => 0, 114 => 0, 115 => 0, 116 => 2, 117 => 0, 118 => 0, 119 => 1, 120 => 8,
        121 => 0, 122 => 0, 123 => 7, 124 => 0, 125 => 0, 126 => 1, 127 => 0, 128 => 0, 129 => 0, 130 => 0,
        131 => 0, 132 => 0, 133 => 0, 134 => 0, 135 => 0, 136 => 6, 137 => 0, 138 => 0, 139 => 0, 140 => 4,
        141 => 8, 142 => 0, 143 => 8, 144 => 0, 145 => 0, 146 => 0, 147 => 0, 148 => 0, 149 => 0, 150 => 0,
        151 => 0, 152 => 12, 153 => 0, 154 => 0, 155 => 0, 156 => 0, 157 => 4, 158 => 6, 159 => 0, 160 => 8,
        161 => 6, 162 => 0, 163 => 13, 164 => 0, 165 => 1, 166 => 0, 167 => 0, 168 => 0, 169 => 0, 170 => 0,
        171 => -1, 172 => 0, 173 => 3, 174 => 0, 175 => 0, 176 => 3, 177 => 6, 178 => 0, 179 => 0, 180 => 0,
        181 => 6, 182 => 0, 183 => 0, 184 => 10, 185 => 0, 186 => 0, 187 => 1, 188 => 0, 189 => 0, 190 => 0,
        191 => 0, 192 => 0, 193 => 0, 194 => 2, 195 => 0, 196 => 0, 197 => 4, 198 => 0, 199 => 0, 200 => 0,
        201 => 0, 202 => 0, 203 => 6, 204 => 0, 205 => 0, 206 => 8, 207 => 0, 208 => 0, 209 => 0, 210 => 8,
        211 => 12, 212 => 0, 213 => -1, 214 => 0, 215 => 0, 216 => 0, 217 => 8, 218 => 0, 219 => 0, 220 => 0,
        221 => 0, 222 => 3, 223 => 0, 224 => 0, 225 => 0, 226 => 2, 227 => 9, 228 => 6, 229 => 0, 230 => 6,
        231 => 6, 232 => 0, 233 => 2, 234 => 0, 235 => 0, 236 => 0, 237 => 0, 238 => 0, 239 => 0, 240 => 0,
        241 => 6, 242 => 0, 243 => 0, 244 => -1, 245 => 2, 246 => 0, 247 => -1, 248 => 0, 249 => 0, 250 => 0,
        251 => 0, 252 => 0, 253 => 0, 254 => 0, 255 => 0 }.freeze
    end

    register('sidebar_interfaces') do
      [ 2423, # ATTACK
        3917, # SKILL
        638,  # QUEST
        3213, # INVENT
        1644, # EQUIPMENT
        5608, # PRAYER
        1151, # NORMAL SPELLS = 1151, ANCIENT = 12855
        -1, # Nothing?
        5065, # FRIENDS
        5715, # IGNORE
        2449, # LOGOUT
        904, # WRENCH
        147, # EMOTE
        962 ].freeze
    end
  end
end

