module Rune::Database::Models
  class Item < Sequel::Model(Rune::Database.service['database.items'][:items])
    plugin :static_cache
    set_primary_key :id
    one_to_one :equipment, class: Rune::Database::Models::Equipment, key: :id


    def stackable?
      stackable
    end

    def noted?
      noted
    end
  end
end