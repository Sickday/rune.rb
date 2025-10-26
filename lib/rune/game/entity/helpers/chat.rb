module Rune::Game::Entity::Helpers::Chat
  attr_reader :messages

  attr_reader :current_message

  MessageData = Struct.new(:effects, :colors, :decompressed, :recompressed)

  def load_chat
    @current_message = nil
    @messages = []
  end

  def chat_message(effects, colors, recompressed, decompressed)
    @messages << MessageData.new(effects, colors, recompressed, decompressed)
  end

  def update_chat
    if @messages.empty?
      @current_message = nil
    else
      @current_message = @messages.shift
      @flags[:chat?] = true
    end
  end
end