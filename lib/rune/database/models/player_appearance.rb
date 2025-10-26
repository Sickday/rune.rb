module Rune::Database::Models
  class PlayerAppearance < Sequel::Model(Rune::Database.service['database.players'][:player_appearance])
    set_primary_key :identifier
  end
end

