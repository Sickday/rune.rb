module Rune::Network
  # The Network Service
  class Service < Rune::Core::Service

    setting :server, reader: true do
      setting :host,                default: ENV['GAME_HOST'] || '0.0.0.0'
      setting :port,                default: ENV['GAME_PORT'] || 43_594
      setting :type,                default: ENV['GAME_SERVER_TYPE'] || 'nio'
    end

    setting :poll, reader: true do
      setting :backend,             default: ENV['GAME_SERVER_POLL_LIB'] || if RUBY_ENGINE == 'jruby'
                                                                          :java
                                                                        else
                                                                          case Gem::Platform.local.os
                                                                          when /darwin/ then :kqueue
                                                                          when /linux/ then :epoll
                                                                          else :ruby
                                                                          end
                                                                        end
      setting :interval,            default: ENV['GAME_SERVER_POLL_INTERVAL']&.to_f || 0.001
    end

    setting :login, reader: true do
      setting :limit,               default: ENV['GAME_LOGIN_LIMIT']&.to_i || 4
      setting :interval,            default: ENV['GAME_LOGIN_INTERVAL']&.to_f || 4.0
      setting :idle_threshold,      default: ENV['GAME_LOGIN_IDLE_THRESHOLD']&.to_i || 8
      setting :min_username_length, default: ENV['GAME_LOGIN_MIN_USERNAME_LENGTH']&.to_i || 1
      setting :max_username_length, default: ENV['GAME_LOGIN_MAX_USERNAME_LENGTH']&.to_i || 20
      setting :min_password_length, default: ENV['GAME_LOGIN_MIN_PASSWORD_LENGTH']&.to_i || 6
      setting :max_password_length, default: ENV['GAME_LOGIN_MAX_PASSWORD_LENGTH']&.to_i || 20
    end

    # Prepares the {Rune::Core::Service} for runtime. Providers are loaded and imported based on the configuration.
    def prepare
      super
      case config.server.type
      when 'nio' then import Rune::Network::Providers::NIOServer
      when 'ruby' then import Rune::Network::Providers::PureRubyServer
      else import Rune::Network::Providers::PureRubyServer
      end
    end

    def stop
      self['server.instance'].shutdown
    end
  end
end

