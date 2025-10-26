module Rune
  module Logger
    Logging.color_scheme('bright',
                         levels: {
                           info: :green,
                           warn: :yellow,
                           error: :red,
                           fatal: %i[white on_red]
                         },
                         date: :white,
                         logger: :white,
                         message: :white
    )

    Logging.logger.root.add_appenders(
      Logging.appenders.stdout(
        'stdout',
        layout: Logging.layouts.pattern(
          pattern: '[%d] %-5l %c: %m\n',
          color_scheme: 'bright'
        )
      ),
      Logging.appenders.file(
        "logs/rune-development-#{Time.now.strftime('%Y-%m-%d')}.log",
        layout: Logging.layouts.pattern(pattern: '[%d] %-5l %c: %m\n')
      )
    )

    autoload :Logging, 'rune/utils/logging'
  end

  # A global logger instance.
  # @return [Logging::Logger] the global logger instance.
  def self.global_logger
    ::Logging.logger[self.name.to_s]
  end
end
