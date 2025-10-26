module Rune::Game::Entity::Helpers::State
  using Rune::Patches::IntegerRefinements

  # @!attribute [r] flags
  # @return [Hash] a map of key value pairs
  attr :flags

  # @!attribute [r] state
  # @return [StateBlock] the state block for the context
  attr :state

  # Is a state update required?
  # @return [Boolean]
  def state_update?
    @flags[:chat?] || @flags[:graphic?] || @flags[:animation?] || looks_update?
  end

  private


  # Initializes and sets the state of required update flags.
  def load_state
    @flags ||= {}
    @flags[:looks?] = true
    @flags[:region?] = true
    @flags[:teleport?] = true
    @state = Rune::Protocol.service['protocol.encoders'][:StateBlock].new
  end

  # Resets the update flags for the Mob.
  def reset_flags
    @flags[:chat?] = false
    @flags[:graphic?] = false
    @flags[:animation?] = false
    @flags[:forced_chat?] = false
    @flags[:looks?] = false

    @flags[:region?] = false
    @flags[:teleport?] = false
    @flags[:moved?] = false
  end
end

