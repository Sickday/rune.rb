module Rune::Cache
  class Archive
    using Rune::Patches::StringRefinements

    def initialize(data)
      data = data.dup
      size = data.decode_u24be
      packed = data.decode_u24be

      # so either the whole archive file is compressed, or each sub-file inside it is
      @packed_whole = size != packed
      data = Bzip2.decompress(data) if @packed_whole

      entries = Array.new(data.decode_u16be) { [data.decode_u32be, data.decode_u24be, data.decode_u24be] }
      @files = entries.to_h { |hash, _size, length| [hash, data.slice!(0, length)] }
    end

    def [](name)
      file = @files.fetch(self.class.name_hash(name))
      @packed_whole ? file : Bzip2.decompress(file)
    end

    def self.name_hash(name)
      name.upcase.each_byte.reduce(0) { |hash, byte| ((hash * 61) + byte - 32) & 0xffffffff }
    end
  end
end