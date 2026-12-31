# A zone is a part of a Pokemon, with all its shades: its fur, its wings, its belly...
class ShinyZone
  attr_reader :shades

  def initialize(shades)
    @shades = shades
  end

  def distance_to(color)
    @shades.map { |shade| shade.usual.distance_to(color) }.min
  end

  def changes?
    @shades.any? { |shade| shade.changes? }
  end

  def changes_the_color?(color)
    !color.looks_like?(shiny_color_of(color))
  end

  # A color that is a little lighter than its closest shade stays a little lighter than the shiny color of this shade.
  def shiny_color_of(color)
    shade = closest_shade_to(color)
    return color if shade.usual == shade.shiny
    lightness = shade.shiny.lightness + color.lightness - shade.usual.lightness
    shade.shiny.with_lightness(lightness)
  end

  private

  def closest_shade_to(color)
    @shades.min_by { |shade| shade.usual.distance_to(color) }
  end
end
