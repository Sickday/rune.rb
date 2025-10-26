# Sent when the client clicks a location on the game screen.
module Rune::Protocol::Decoders
  module MouseClick
    include Rune::Logger::Logging

    using Rune::Patches::StringRefinements

    OPERATION_CODES = [19].freeze
    # A mouse click event.
    # @param delay [Integer] the amount of time (in ms) that has passed since the last MouseClick was sent.
    # @param right? [Boolean] was this a right click?
    # @param x [Integer] the x coordinate of the click
    # @param y [Integer] the y coordinate of the click
    Click = Struct.new(:delay, :right?, :x, :y) do
      include Rune::Logger::Logging

      def inspect
        "[MouseClickDelay=#{self.delay},X=#{self.x},Y=#{self.y}]"
      end
    end

    # Parses the MouseClick
    def decode(ctx)
      data = @buffer.decode_u32be
      coordinates = data & 0x3FFFF
      click = Click.new((data >> 20) * 50, (data >> 19 & 0x1) == 1, coordinates & 765, coordinates / 765)
      debug "(#{ctx.client.metadata[:ip]}) #{click.inspect}"
    end
  end
end


