module Rune::Database::Seeders::PlayerProfile
  extend self

  def seed(count = 1)
    count.times.collect do
      Rune::Database::Models::PlayerProfile.create(
        username: Faker::FunnyName.two_word_name.downcase.gsub(' ', '_'),
        password: Faker::Internet.password)
    end
  end
end

