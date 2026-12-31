# Two names of the old system that the rest of the game still uses

# For calculateShinyHueOffset, in FusionSprites.rb. The colors are now in SHINY_ZONES
SHINY_COLOR_OFFSETS = {}

class Bitmap
  # For StartersSelectionScene.rb, which empties the old cache of the shiny pictures so we adapt but There is no cache anymore!
  def update_shiny_cache(dex_number, name)
  end
end
