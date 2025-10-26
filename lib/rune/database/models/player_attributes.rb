module Rune::Database::Models
  class PlayerAttributes < Sequel::Model(Rune::Database.service['database.players'][:player_attributes])
    set_primary_key :identifier
  end
end

