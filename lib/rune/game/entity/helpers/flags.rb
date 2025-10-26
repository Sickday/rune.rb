# Functions to toggle, load and reset update flags for an Entity.
module Rune::Game::Entity::Helpers::Flags

  # Toggles the Mob's corresponding value for the passed update type within <@flags>.
  # For example, if we want to schedule a graphic update, we would pass the type :graphic as well as the actual graphic object:
  #
  #  Mob#update(:graphic, gfx: Rune::Game::Entity::Graphic)
  #
  # This will toggle the value of the Mob#flags[:graphic?] key to true which will cause a graphic update flag mask and the Graphic object's data to be added to the context's state block in the next ContextSynchronizationPacket.
  #
  # @param type [Symbol] the type of update to schedule
  # @param assets [Hash] the assets for the update
  def update(type, assets = {})
    case type
    when :teleport
      @profile.location.set(assets[:to])
      @position[:current] = @profile.location.to_position
      @movement[:type] = :TELEPORT
      @flags[:teleport?] = true
      @flags[:region?] = true
    when :level_up
      if @profile.stats.level_up?
        level_info = @profile.stats.level_up
        if level_info[:level] == 99
          @client.write_text("Congratulations, you've reached the highest possible #{level_info[:skill].to_s.capitalize} level of 99!")
        else
          @client.write_text("Congratulations, your #{level_info[:skill].to_s.capitalize} level is now #{level_info[:level]}!")
        end
      end
      update(:stats)
      @flags[:looks?] = true
    when :equipment
      @client.channel.write_packets([].tap do |bundle|
        @equipment.each do |slot, stack|
          bundle << { type: :UpdateSlottedItem, data: { slot: @equipment.keys.index(slot), slot_data: stack }}
        end
      end)
    when :inventory then @client.channel.write_packets([{ type: :UpdateItems, data: { data: @inventory[:container].data, size: 28 }}])
    when :sidebars then Rune::CurrentProtocol::SIDEBAR_INTERFACES.each { |key, value| Rune::Network::Dispatcher.write_message(@client,:DisplaySidebar, menu_id: key, form: value) }
    when :stats
      @client.write([
                      { type: :SkillUpdate,
                        data: {id: 0, level: @profile.skills.attack_level, experience: @profile.skills.attack_experience } },
                      { type: :SkillUpdate,
                        data: {id: 1, level: @profile.skills.defence_level, experience: @profile.skills.defence_experience} },
                      { type: :SkillUpdate,
                        data: {id: 2, level: @profile.skills.strength_level, experience: @profile.skills.strength_experience} },
                      { type: :SkillUpdate,
                        data: {id: 3, level: @profile.skills.hitpoints_level, experience: @profile.skills.hitpoints_experience} },
                      { type: :SkillUpdate,
                        data: {id: 4, level: @profile.skills.range_level, experience: @profile.skills.range_experience} },
                      { type: :SkillUpdate,
                        data: {id: 5, level: @profile.skills.prayer_level, experience: @profile.skills.prayer_experience} },
                      { type: :SkillUpdate,
                        data: {id: 6, level: @profile.skills.magic_level, experience: @profile.skills.magic_experience} },
                      { type: :SkillUpdate,
                        data: {id: 7, level: @profile.skills.cooking_level, experience: @profile.skills.cooking_experience} },
                      { type: :SkillUpdate,
                        data: {id: 8, level: @profile.skills.woodcutting_level, experience: @profile.skills.woodcutting_experience} },
                      { type: :SkillUpdate,
                        data: {id: 9, level: @profile.skills.fletching_level, experience: @profile.skills.fletching_experience} },
                      { type: :SkillUpdate,
                        data: {id: 10, level: @profile.skills.fishing_level, experience: @profile.skills.fishing_experience} },
                      { type: :SkillUpdate,
                        data: {id: 11, level: @profile.skills.firemaking_level, experience: @profile.skills.firemaking_experience} },
                      { type: :SkillUpdate,
                        data: {id: 12, level: @profile.skills.crafting_level, experience: @profile.skills.crafting_experience} },
                      { type: :SkillUpdate,
                        data: {id: 13, level: @profile.skills.smithing_level, experience: @profile.skills.smithing_experience} },
                      { type: :SkillUpdate,
                        data: {id: 14, level: @profile.skills.mining_level, experience: @profile.skills.mining_experience} },
                      { type: :SkillUpdate,
                        data: {id: 15, level: @profile.skills.herblore_level, experience: @profile.skills.herblore_experience} },
                      { type: :SkillUpdate,
                        data: {id: 16, level: @profile.skills.agility_level, experience: @profile.skills.agility_experience} },
                      { type: :SkillUpdate,
                        data: {id: 17, level: @profile.skills.thieving_level, experience: @profile.skills.thieving_experience} },
                      { type: :SkillUpdate,
                        data: {id: 18, level: @profile.skills.slayer_level, experience: @profile.skills.slayer_experience} },
                      { type: :SkillUpdate,
                        data: {id: 19, level: @profile.skills.farming_level, experience: @profile.skills.farming_experience} },
                      { type: :SkillUpdate,
                        data: {id: 20, level: @profile.skills.runecrafting_level, experience: @profile.skills.runecrafting_experience} }
                    ])
    when :morph
      @appearance.to_mob(assets[:mob_id])
      @flags[:looks?] = true
    when :overhead
      @appearance.to_head(assets[:head_icon] <= 7 && assets[:head_icon] >= -1 ? assets[:head_icon] : 0)
      @flags[:looks?] = true
    when :region
      @regional = @position[:current].regional
      @flags[:region?] = true
    when :looks
      @flags[:looks?] = true
    when :graphic
      @graphic = assets[:graphic]
      @flags[:graphic?] = true
    when :animation
      @animation = assets[:animation]
      @flags[:animation?] = true
    else err "Unrecognized update type! #{type}"
    end
  end
end


