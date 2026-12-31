module Rune::Protocol::Encoders

  module Rune::Protocol::Encoders
    class ContextSynchronization < Rune::Network::Packet
      END_OF_LIST = ('1' * 11).freeze

      def initialize(data)
        viewer = data[:context]
        @bits = String.new
        @blocks = String.new(encoding: Encoding::BINARY)

        encode_self(viewer)
        @bits << '00000000' # nobody else on screen, for now
        @bits << END_OF_LIST unless @blocks.empty?

        super([@bits].pack('B*') + @blocks, op_code: 81, type: :VARIABLE_SHORT)
      end

      private

      def encode_self(viewer)
        @bits << (viewer.flags[:teleport?] ? placement(viewer) : viewer.move_bits)
        @blocks << viewer.state.buffer if viewer.state_update?
      end

      def placement(viewer)
        position = viewer.position.current
        format('111%02b%d%d%07b%07b',
               position.z,
               viewer.flags[:region?] ? 1 : 0,
               viewer.state_update? ? 1 : 0,
               position.local_y,
               position.local_x)
      end
    end
  end
end


