module Rune::Database::Models
  class Equipment < Sequel::Model(Rune::Database.service['database.items'][:equipment])
    plugin :static_cache
    set_primary_key :id
  end
end