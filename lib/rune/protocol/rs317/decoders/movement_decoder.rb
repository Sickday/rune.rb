module Rune::Protocol::Decoders
  module Movement
    using Rune::Patches::StringRefinements

    include Rune::Logger::Logging

    # The Operation Codes for this packet.
    # @return [Array<Integer>] the operation codes for this packet.
    OPERATION_CODES = [98, 164, 248].freeze

    # Parses the MovementPacket
    # @param context [Rune::Game::Entity::Context] the context to decode for
    def decode(context)
      debug "Received movement packet: #{@operation_code}"
      len = length
      len -= 14 if @operation_code == 248

      steps = (len - 5) / 2
      return unless steps.positive?

      path = []
      first_x = @buffer.decode_u16le_add
      steps.times do |itr|
        path[itr] ||= [@buffer.decode_u8, @buffer.decode_u8]
      end

      first_y = @buffer.decode_u16be
      context.movement[:running] = @buffer.decode_u8_negate == 1

      positions = []
      positions << Rune::Game::Map::Position.new(first_x, first_y)
      steps.times do |itr|
        positions << Rune::Game::Map::Position.new(path[itr][0] + first_x,
                                                     path[itr][1] + first_y)
      end

      debug "Pushing path: #{positions}"
      context.push_path(positions.flatten.compact) unless positions.empty?
    end
  end
end


