module Input
  USE      = C
  BACK     = B
  ACTION   = A
  JUMPUP   = L
  JUMPDOWN = R
  SPECIAL  = Z
  AUX1     = L
  AUX2     = R

  class << self
    unless method_defined?(:orig_press?)
      alias orig_press? press?
      alias orig_trigger? trigger?
      alias orig_repeat? repeat?
      alias orig_release? release? if method_defined?(:release?)
      alias orig_time? time? if method_defined?(:time?)
    end

    def resolve_button(key)
      sys = $PokemonSystem
      return key if !sys
      if sys.swap_back_action == 1
        if key == BACK
          key = ACTION
        elsif key == ACTION
          key = BACK
        end
      end
      if sys.swap_confirm_cancel == 1
        if key == USE
          key = BACK
        elsif key == BACK
          key = USE
        end
      end
      return key
    end

    def press?(key)
      return orig_press?(resolve_button(key))
    end

    def trigger?(key)
      return orig_trigger?(resolve_button(key))
    end

    def repeat?(key)
      return orig_repeat?(resolve_button(key))
    end

    if method_defined?(:orig_release?)
      def release?(key)
        return orig_release?(resolve_button(key))
      end
    end

    if method_defined?(:orig_time?)
      def time?(key)
        return orig_time?(resolve_button(key))
      end
    end
  end

  # unless defined?(update_KGC_ScreenCapture)
  #   class << Input
  #     alias update_KGC_ScreenCapture update
  #   end
  # end

  # def self.update
  #   update_KGC_ScreenCapture
  #   if trigger?(Input::F8)
  #     pbScreenCapture
  #   end
  # end
end

module Mouse
  module_function

  # Returns the position of the mouse relative to the game window.
  def getMousePos(catch_anywhere = false)
    return nil unless Input.mouse_in_window || catch_anywhere
    return Input.mouse_x, Input.mouse_y
  end
end
