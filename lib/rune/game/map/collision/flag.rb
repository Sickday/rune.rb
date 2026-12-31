module Rune::Game::Map::Collision::Flag
  # Fills an entire tile
  FULL = 0x100

  # Blocks projectiles
  PROJECTILES = 9

  # Closed to everything; nothing can traverse over it
  CLOSED = 0x3FFFF

  def self.side(direction) = 1 << direction
end