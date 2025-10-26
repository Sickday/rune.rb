module Rune::Database::Models
  class PlayerSkills < Sequel::Model(Rune::Database.service['database.players'][:player_skills])
    set_primary_key :identifier
  end
end

