module Rune::Cache::Definitions

  def self.split(config, name)
    _count, *lengths = config["#{name}.idx"].unpack('n*')
    data = config["#{name}.dat"]
    offset = 2

    lengths.map { |length| data.byteslice(offset, length).tap { offset += length } }
  end
end