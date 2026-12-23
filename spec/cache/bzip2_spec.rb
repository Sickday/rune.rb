# frozen_string_literal: true

require 'bundler/setup'
require 'rspec'
require 'rune/cache'

RSpec.describe Rune::Cache::Bzip2 do
  def decompress(hex) = described_class.decompress([hex].pack('H*'))

  it 'decompresses text' do
    data = '314159265359d54b57bd000004d78000104005200010002e239f802000314c269a034c41a83468d1a68c9c224436a18ed550d19c30e9bc51e0' \
           '8681462dab2fc5dc914e14243552d5ef40'
    expect(decompress(data)).to eq("Rune scimitar\nA vicious, curved sword.\n")
  end

  it 'decompresses runs of the same byte' do
    data = '31415926535953fefef2000004d100e000002038000008a000310c082bf532328ddf49a445a8e2267c5dc914e142414ffbfbc8'
    expect(decompress(data)).to eq(('a' * 4) + ('b' * 300) + ("\x00\xFF".b * 3) + ('c' * 5))
  end

  it 'decompresses data with several blocks' do
    data = '3141592653591ed863b500138701003ff0200070400c029543099c54151e550547aa82a3e54151854151954151a54151b54151faa0a8e2a0a8' \
           'e98a0ac9329acb7d86bdc00138700801ff81000382006014aa184ce2a0a8f150547b54151f2a0a8c2a0a8caa0a8d2a0a8daa0a8fd50547150' \
           '5474c50564994d67b229fff0004e2c0400ffc08001a829509a1814aa1826e521518a42a319a42a3450a8c142a3250a8d142a3650a8fca151c' \
           '2854745dc914e1424122297960'
    expect(decompress(data)).to eq('abcdefghij' * 25_000)
  end

  it 'decompresses empty data' do
    expect(decompress('17724538509000000000')).to eq('')
  end

  it 'rejects data that is not bzip2' do
    expect { described_class.decompress('not bzip2 at all') }.to raise_error(ArgumentError)
  end

  it 'rejects data that is cut short' do
    expect { decompress('314159265359d54b57bd000004d78000') }.to raise_error(EOFError)
  end
end
