module Rune::Game::Entity::Helpers::Movement
  # @return [Hash] a hash containing the movement type and waypoints.
  attr :movement

  # @return [Hash] a map of local mobs and players
  attr :locals

  # @return [EntityPosition] the current previous positions of the mob in the virtual game map.
  attr :position

  EntityPosition = Struct.new(:current, :previous)
  # Initializes and sets the movement and locals objects.
  def load_movement
    @position = EntityPosition.new(definition.location.to_position, definition.location.to_position)
    @regional = @position.current.regional
    @movement = { type: :TELEPORT,
                  directions: { primary: Rune::Game::Map::DIRECTIONS[:NONE],
                                secondary: Rune::Game::Map::DIRECTIONS[:NONE],
                                previous: Rune::Game::Map::DIRECTIONS[:NORTH] },
                  waypoints: { next: [],
                               previous: [] } }
    @locals = { mobs: [], players: [] }
  end

  # Toggles the running mode for the queue.
  def toggle_run
    @movement[:running] = true
  end

  # Clears the queue
  def clear_waypoints
    @movement[:waypoints][:next]&.clear
    @movement[:waypoints][:previous]&.clear
  end

  # Teleports the Mob to a new position.
  # @param to [Rune::Game::Map::Position] the position to teleport to.
  def teleport(to)
    clear_waypoints
    update(:teleport, to: to)
    update(:region)
  end

  # Pushes a path to the queue
  # @param path [Array] an array of positions that make up the path
  def push_path(path)
    log "Adding path: #{path.inspect}"
    clear_waypoints unless @movement[:waypoints][:next].empty?
    push_primary_step(path.shift)
    path.each {|position| push_step(position)}
  end

  # The number of waypoints left in the movement path
  # @return [Integer] the number of steps left.
  def waypoint_size
    @movement[:waypoints][:next].size
  end

  # Resets the movement
  def reset_movement
    if (@movement[:waypoints][:next].empty? || @movement[:type] == :TELEPORT) && @movement[:type] != :NONE
      @movement[:type] = :STAND
    end
    @movement[:running] = false
  end

  private

  # Pulse through the queue
  def move
    update(:region) if region_change?

    directions = [Rune::Game::Map::DIRECTIONS[:NONE],
                  Rune::Game::Map::DIRECTIONS[:NONE]]

    # world = @player.world
    # collision = @player.world[:collision_manager]

    next_point = @movement[:waypoints][:next].shift
    info "Got point #{next_point&.inspect}" unless next_point.nil?

    unless next_point.nil?
      directions[0] = Rune::Game::Map::Direction.between(@position.current, next_point)
      info "Worked out 1st direction to be #{Rune::Game::Map::DIRECTIONS.key(directions.first)}"

      # Handle collision here
      # Add this point to the previous waypoints
      @movement[:waypoints][:previous] << next_point
      # Set the direction
      @movement[:directions][:primary] = directions[0]
      # Ensure the previous position is re-assigned if there was no initial movement (indicating we're starting a path)
      @position.previous = @position.current if @movement[:type] == :NONE
      #@position[:current].move(Rune::Game::Map::X_DELTAS[directions[0]], Rune::Game::Map::Y_DELTAS[directions[0]])
      @position.current = next_point
      @movement[:type] = :WALK

      info "Updated Pos to #{@position.current.inspect}"
    end
  end

  # Push the very first step into the queue
  # @param next_position [Rune::Game::Map::Position] the next position.
  def push_primary_step(next_position)
    info "Adding primary position #{next_position.inspect}"
    # First we clear all previous waypoints as this is the first step in the path
    @movement[:waypoints][:previous].clear
    push_step(next_position)
  end

  # Push a step into the queue
  def push_step(position)
    # Get the next position
    current = @movement[:waypoints][:next].last
    current ||= @position.current
    info "Current step: #{current.inspect}"
    push_forward_step(current, position)
  end

  # Pushes a forward set of steps to the queue
  # @param current_step [Rune::Game::Map::Position] the current position
  # @param next_step [Rune::Game::Map::Position] the next position
  def push_forward_step(current_step, next_step)
    height = next_step.z
    delta_x = next_step.x - current_step.x
    delta_y = next_step.y - current_step.y

    # region_manager = @player.world[:region_manager]
    # region = region_manager.region_for_position(current_step)
    max = [delta_x.abs, delta_y.abs].max || delta_x.abs || 0

    info "Calculating #{max} steps"
    itr = 0
    max.times do
      itr += 1
      if delta_x < 0
        delta_x += 1
      elsif delta_x > 0
        delta_x -= 1
      end

      if delta_y < 0
        delta_y += 1
      elsif delta_y > 0
        delta_y -= 1
      end

      step = Rune::Game::Map::Position.new((next_step.x - delta_x), (next_step.y - delta_y), height)
      info "Added step #{itr} #{step.inspect}"
      @movement[:waypoints][:next] << step
    end
  end

  # Checks if there should be a RegionLoadMessage should be sent to tell the client to load a new region
  def region_change?
    delta_x = @position.current.x - (@regional.x * 8)
    delta_y = @position.current.y - (@regional.y * 8)
    delta_x < 16 || delta_x >= 88 || delta_y < 16 || delta_y >= 88
  end

  # The size of the queue
  def size
    @movement[:waypoints][:next].size
  end
end

