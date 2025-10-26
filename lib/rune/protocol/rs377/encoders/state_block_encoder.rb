module Rune::Protocol::Encoders
  class StateBlock
    using Rune::Patches::IntegerRefinements
    using Rune::Patches::StringRefinements

    # @return [Integer] the mask
    attr_reader :mask

    # @return [Rune::Protocol::BitString] the buffer
    attr_reader :buffer

    # Constructs a new StateBlock.
    def initialize
      @buffer = Rune::Protocol::BitString.new
      @mask = 0
    end

    def reset
      reset_mask
      reset_buffer
    end

    # Generate a buffer containing data related to aspects of the player's state such as current graphics, animation, chat, and looks.
    def generate(flags, context, should_reset = false)
      reset if should_reset
      encode_mask(flags)
      encode_graphic(context) if flags[:graphic?]
      encode_animation(context) if flags[:animation?]
      encode_chat(context) if flags[:chat?]
      encode_looks(context) if flags[:looks?]
    end

    # Resets the mask value
    def reset_mask; @mask = 0; end

    # Resets the buffer (clears it out).
    def reset_buffer; @buffer.clear; end

    def encode_looks(context)
      # Writing the looks buffer size and payload to the state buffer.
      @buffer << context.looks
                        .buffer
                        .length
                        .encode_u8
      @buffer << context.looks
                        .buffer
                        .reverse
    end

    def encode_mask(flags)
      # Attributes:
      # ForcedMove
      @mask |= 0x100 if flags[:force_move?]
      # Graphics
      @mask |= 0x200 if flags[:graphic?]
      # Animation
      @mask |= 0x8 if flags[:animation?]
      # Forced Chat
      @mask |= 0x10 if flags[:force_chat?]
      # Chat
      @mask |= 0x40 if flags[:chat?]
      # Face Entity
      @mask |= 0x1 if flags[:face_mob?]
      # Appearance
      @mask |= 0x4 if flags[:looks?]
      # Face Coordinates
      @mask |= 0x2 if flags[:turn_to?]
      # Primary Hit
      @mask |= 0x80 if flags[:primary_hit?]
      # Secondary Hit
      @mask |= 0x400 if flags[:secondary_hit?]
      # Append the mask
      if @mask >= 0x100
        @mask |= 0x20
        @buffer << @mask.encode_u16le
      else
        @buffer << @mask.encode_u8
      end
    end

    # Encodes a graphic to the state buffer
    def encode_graphic(context)
      @buffer << context.graphic.id.encode_u16be
      @buffer << (context.graphic.height << 16 | context.graphic.delay).encode_u32be
    end

    # Writes a context animation to a message.
    def encode_animation(context)
      @buffer << context.animation.id.encode_u16le
      @buffer << context.animation.delay.encode_u8_negate
    end

    # Writes a chat to the message
    def encode_chat(context)
      @buffer << (context.current_message.colors << 8 | context.current_message.effects).encode_u16le
      @buffer << context.profile.attributes
                        .rights
                        .encode_u8_negate
      @buffer << context.current_message
                        .text.size
                        .encode_u8_add
      @buffer << context.current_message
                        .text
                        .ubytes
                        .collect {_1.mutate(:ADD)}
                        .pack('C*')
    end
  end
end
