class AnimatedBitmap
  def shiftAllColors(dex_number, body_shiny, head_shiny)
    head_shiny = true unless isFusion(dex_number)
    return unless head_shiny || body_shiny

    head = ShinyPaletteFinder.head_of(dex_number)
    body = ShinyPaletteFinder.body_of(dex_number)
    if head.known? && body.known?
      self.bitmap = bitmap.shine(head, body, head_shiny, body_shiny)
    else
      turn_the_hue(dex_number, body_shiny, head_shiny)
    end
  end

  private

  # FallBack: shiny like in the original game.
  def turn_the_hue(dex_number, body_shiny, head_shiny)
    hue = GameData::Species.calculateShinyHueOffset(dex_number, body_shiny, head_shiny)
    shiftColors(hue)
  end
end
