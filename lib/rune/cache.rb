module Rune
  # Cache-related objects, modules, and classes.
  module Cache
    # The number of archives in the cache.
    # @return [Integer]
    ARCHIVE_COUNT = 0x9

    # The size of a single index
    # @return [Integer]
    INDEX_SIZE = 0x6

    # The size of a single data header
    # @return [Integer]
    HEADER_SIZE = 0x8

    # The size of a chunk of data
    # @return [Integer]
    CHUNK_SIZE = 0x200

    # The size of a single data block
    # @return [Integer]
    BLOCK_SIZE = HEADER_SIZE + CHUNK_SIZE

    # The Jaggrab indicies
    # @return [Hash<String, Integer>] the jaggrab indicies.
    JAGGRAB_INDICIES = {
      'title' => 1,
      'config' => 2,
      'interface' => 3,
      'media' => 4,
      'versionlist' => 5,
      'textures' => 6,
      'wordenc' => 7,
      'sounds' => 8
    }.freeze

    # The Jaggrab paths
    # @return [Hash<Regex,String>] the jaggrab paths.
    JAGGRAB_PATHS = {
      /\.pack200$/ => 'runescape.pack200',
      /\.js5$/ => 'runescape.js5',
      /\.pack$/ => 'unpackclass.pack',
      /^crc/ => 'crc',
      /^config/ => 'config',
      /^title/ => 'title',
      /^interface/ => 'interface',
      /^media/ => 'media',
      /^sounds/ => 'sounds',
      /^textures/ => 'textures',
      /^versionlist/ => 'versionlist',
      /^wordenc/ => 'wordenc'
    }.freeze

    autoload :Bzip2,              'rune/cache/bzip2'
    autoload :FileDescriptor,     'rune/cache/file_descriptor'
    autoload :FileSystem,         'rune/cache/file_system'
    autoload :Index,              'rune/cache/index'
    autoload :Service,            'rune/cache/service'

    # The Cache service.
    # @return [Rune::Cache::Service] the cache service.
    def self.service; Rune::Cache::Service.instance end
  end
end
