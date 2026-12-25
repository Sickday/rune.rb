module Rune::Cache
  class Decoder
    using Rune::Patches::StringRefinements

    def decode(_data)
      raise "Cache decoders must implement `Decoder#decode(data)` method. #{self.class.name} is missing that implementation."
    end

    def optional(data)
      value = data.decode_u16be
      value == 0xffff ? -1 : value
    end

    def action(data)
      text = data.decode_tstring
      text unless text.casecmp?('hidden')
    end
  end
end