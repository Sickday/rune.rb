module Rune::Cache
  class Index
    include Rune::Logger::Logging

    attr_reader :size
    attr_reader :block

    def initialize(size, block)
      @size = size
      @block = block
    end

    class << self
      using Rune::Patches::StringRefinements

      def decode(buffer)
        buffer = buffer.ubytes
        raise "Unexpected buffer length. Buffer #{buffer.length}, Expected: #{Rune::Cache::INDEX_SIZE}" if buffer.length != Rune::Cache::INDEX_SIZE

        size = (buffer[0] << 16) | (buffer[1] << 8) | buffer[2]
        block = (buffer[3] << 16) | (buffer[4] << 8) | buffer[5]

        Index.new(size, block)
      end
    end
  end
end