module Rune::Cache::Map
  class Index
    attr_reader :squares

    def initialize(file_system, data)
      @fs = file_system
      @squares = data.bytes.each_slice(7).to_h do |row|
        id, land, locs = row.pack('C*').unpack('nnn')
        [id, Rune::Cache::Map::Square.new(id, land, locs)]
      end
    end

    def size = @squares.size

    def at(x, y) = @squares[((x / 64) << 8) | (y / 64)]

    def area(square) = read(square.area)

    def locs(square) = read(square.locs)

    private

    def read(file) = Zlib.gunzip(@fs.get_file(Rune::Cache::FileDescriptor.new(4, file)))
  end
end