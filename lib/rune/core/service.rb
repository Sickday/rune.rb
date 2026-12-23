module Rune::Core
  # A Service
  # @abstract
  class Service
    extend Dry::Configurable
    include Dry::Container::Mixin
    include Rune::Logger::Logging
    include Singleton

    # Constructs a new instance of {Service} and sets the name to the class name.
    def initialize
      @name = self.class.name.split('::')[-2]
      super
    end

    # Prepares the service for use. Providers are loaded and imported based on the configuration.
    def prepare(options)
      info "Preparing #{@name} service."

      # Determine directory based on the class of the current instance
      class_directory = File.dirname(self.class.instance_method(:prepare).source_location.first)
      providers_directory = File.join(class_directory, 'providers', '*.rb')

      # Load providers
      Dir[providers_directory].sort.each { |provider| require provider }
    end
  end
end