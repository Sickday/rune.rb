module Rune::Database::Models
  class PlayerProfile < Sequel::Model(Rune::Database.service['database.players'][:player_profile])
    set_primary_key :identifier

    one_to_one :appearance, class: Rune::Database::Models::PlayerAppearance, key: :identifier
    one_to_one :attributes, class: Rune::Database::Models::PlayerAttributes, key: :identifier
    one_to_one :items, class: Rune::Database::Models::PlayerItems, key: :identifier
    one_to_one :status, class: Rune::Database::Models::PlayerStatus, key: :identifier
    one_to_one :location, class: Rune::Database::Models::PlayerLocation, key: :identifier
    one_to_one :skills, class: Rune::Database::Models::PlayerSkills, key: :identifier

    def self.fetch_profile(username)
      PlayerProfile.where(username: username).first
    end
  end
end

