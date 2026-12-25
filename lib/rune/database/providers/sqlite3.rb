module Rune::Database::Providers
  ##
  # A namespace for the SQLite3 database provider.
  SQLite3 = Dry::Container::Namespace.new('database') do
    extend Rune::Logger::Logging

    begin
        require 'sqlite3'
    rescue LoadError
      error 'Unable to load the `sqlite3` gem. Install it using `gem install sqlite3`, then retry this command.'
      exit
    end

    connection_prefix = 'sqlite://'

    register(
      'players',
      Sequel.connect("#{connection_prefix}#{File.expand_path(ENV['RRB_DB_FILE'] || 'database/schema/sqlite3.sqlite', Dir.pwd)}")
    )

    register(
      'items',
      Sequel.connect("#{connection_prefix}data/items.db")
    )

  rescue StandardError => e
    error "An error occurred while setting up a SQLite3 database: #{e.message}", e.backtrace&.join("\n")
  end
end

