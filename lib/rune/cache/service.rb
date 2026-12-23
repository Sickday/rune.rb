module Rune::Cache
  class Service < Rune::Core::Service

    setting :version, reader: true, default: ENV['TARGET_VERSION']&.to_i || 317
    setting :path, reader: true, default: ENV['CACHE_PATH'] || 'cache'

    def prepare(options)
      register('cache.file_system', Rune::Cache::FileSystem.new("#{config.path}/#{config.version}/"))
      super
    end

    def stop
      self['cache.file_system'].close
    end
  end
end
