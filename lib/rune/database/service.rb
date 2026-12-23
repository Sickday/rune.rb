module Rune::Database
  class Service < Rune::Core::Service

    setting :database, reader: true do
      setting :adapter, default: ENV['RRB_DB_ADAPTER'] || 'sqlite'
    end

    def prepare(options)
      super
      case config.database.adapter
      when 'pg', 'postgres', 'postgresql' then import Rune::Database::Providers::PostgreSQL
      when 'sqlite', 'sqlite3' then import Rune::Database::Providers::SQLite3
      end
    end
  end
end

