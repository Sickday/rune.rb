module Rune::Contracts
  class CredentialsContract < Dry::Validation::Contract
    schema do
      required(:username).filled(:string)
      required(:password).filled(:string)
    end

    rule(:username, :password) do
      key(:username).failure(text: "is too short! #{values[:username]}", code: Rune::Network::LOGIN_RESPONSES[:BAD_CREDENTIALS]) if values[:username].length < Rune::Network::Service.login.min_username_length
      key(:username).failure(text: "is too long! #{values[:username]}", code: Rune::Network::LOGIN_RESPONSES[:BAD_CREDENTIALS]) if values[:username].length > Rune::Network::Service.login.max_username_length
      key(:password).failure(text: "is too short! #{values[:password].chars.collect { '*' }.join}", code: Rune::Network::LOGIN_RESPONSES[:BAD_CREDENTIALS]) if values[:password].length < Rune::Network::Service.login.min_password_length
      key(:password).failure(text: "is too long! #{values[:password].chars.collect { '*' }.join}", code: Rune::Network::LOGIN_RESPONSES[:BAD_CREDENTIALS]) if values[:password].length > Rune::Network::Service.login.max_password_length
    end
  end
end

