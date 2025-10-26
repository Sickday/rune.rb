module Rune::Cache
  class Service < Rune::Core::Service

    setting :server, reader: true do
      setting :jaggrab_host, default: ENV['JAGGRAB_HOST'] || '0.0.0.0'
      setting :jaggrab_port, default: ENV['JAGGRAB_PORT'] || 43_595

      setting :http_host, default: ENV['HTTP_HOST'] || '0.0.0.0'
      setting :http_port, default: ENV['HTTP_PORT'] || 8080

      setting :ondemand_host, default: ENV['ONDEMAND_HOST'] || '0.0.0.0'
      setting :ondemand_port, default: ENV['ONDEMAND_PORT'] || 43_596
    end

    setting :version, reader: true, default: ENV['TARGET_VERSION']&.to_i || 317
    setting :path, reader: true, default: ENV['CACHE_PATH'] || 'cache'

    def prepare
      register('cache.file_system', Rune::Cache::FileSystem.new("#{config.path}/#{config.version}/"))
      super
      import Rune::Cache::Providers::EventMachineCacheServer
    end

    def start
      self['cache.server.instance'].run
    end

    def stop
      self['cache.file_system'].close
      self['cache.server.instance'].shutdown
    end
  end
end
