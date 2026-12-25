module Rune::Cache
  class Service < Rune::Core::Service

    setting :version, reader: true, default: ENV['TARGET_VERSION']&.to_i || 317
    setting :path, reader: true, default: ENV['CACHE_PATH'] || 'cache'

    def prepare(options)
      register('cache.file_system', Rune::Cache::FileSystem.new("#{config.path}/"))
      super

      JAGGRAB_INDICIES.each do |name, file|
        data = self['cache.file_system'].get_file(Rune::Cache::FileDescriptor.new(0, file))
        info "Loaded archive for #{name}"
        register("cache.archives.#{name}", Rune::Cache::Archive.new(data))
      rescue IOError => e
        error "Encountered IOError while reading #{name}: #{e.message}"
      end

      config_archive = self['cache.archives.config']
      register("cache.definitions.npc", Rune::Cache::Definitions::NPC.load(config_archive))
      info "Loaded #{self['cache.definitions.npc'].length} NPC definitions."

      register('cache.definitions.item', Rune::Cache::Definitions::Item.load(config_archive))
      info "Loaded #{self['cache.definitions.item'].length} Item definitions."

      register('cache.definitions.loc', Rune::Cache::Definitions::Loc.load(config_archive))
      info "Loaded #{self['cache.definitions.loc'].length} Loc definitions."

      register('cache.maps', Rune::Cache::Map::Index.new(self['cache.file_system'], self['cache.archives.versionlist']['map_index']))
      info "Loaded #{self['cache.maps'].size} map squares."
    end

    def stop
      self['cache.file_system'].close
    end
  end
end
