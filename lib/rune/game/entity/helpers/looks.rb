module Rune::Game::Entity::Helpers::Looks
  include Rune::Logger::Logging

  using Rune::Patches::IntegerRefinements

  # @return [LooksBlock]
  attr_reader :looks

  # Initializes Appearance for the Context.
  def load_looks
    @appearance = @profile.appearance
    @looks = Rune::Protocol.service['protocol.encoders'][:LooksBlock].new
    @flags[:looks?] = true
  end

  def looks_update?
    @flags[:looks?]
  end

  def to_mob(id)
    @appearance.update(mob_id: id)
    @flags[:looks?] = true
  end

  def from_mob
    @appearance.update(mob_id: -1)
    @flags[:looks?] = true
  end

  def to_head(id)
    @appearance.update(head_icon: id)
    @flags[:looks?] = true
  end

  private

  # Decodes the appearance update and updates the appearance state.
  # @param payload [String] the appearance payload.
  def decode_appearance(payload)
    @appearance.update(gender: payload.decode_u8,
                               head: payload.decode_u8,
                               beard: payload.decode_u8,
                               chest: payload.decode_u8,
                               arms: payload.decode_u8,
                               hands: payload.decode_u8,
                               legs: payload.decode_u8,
                               feet: payload.decode_u8,
                               hair_color: payload.decode_u8,
                               torso_color: payload.decode_u8,
                               leg_color: payload.decode_u8,
                               feet_color: payload.decode_u8,
                               skin_color: payload.decode_u8)
  end
end

