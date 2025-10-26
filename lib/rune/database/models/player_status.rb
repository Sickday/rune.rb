module Rune::Database::Models
  class PlayerStatus < Sequel::Model(Rune::Database.service['database.players'][:player_status])
    set_primary_key :identifier
  end
end

