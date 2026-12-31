# A color that the shiny half lends to an area: it becomes the middle color of this area
# The lights of the area stay lighter than it, and the shadows stay darker
class ShinyLentColor
  BLACK = 0
  WHITE = 1
  LEAST_CONTRAST = 0.3        # The lights keep at least 30% of their contrast, even when the lent color is white
  LEAST_HEIGHT = 0.01         # Nothing can be divided by 0.

  def initialize(lent_color, area)
    @lent_color = lent_color
    @area = area
    @old_middle = area.middle_color.lightness
    @new_middle = [lent_color.lightness, highest_middle].min
  end

  # Gives { color => new color }.
  def new_colors
    @area.colors.to_h { |color| [color, @lent_color.with_lightness(new_lightness_of(color))] }
  end

  private

  def new_lightness_of(color)
    gap = color.lightness - @old_middle
    return @new_middle + gap * contrast_of_the_lights if gap > 0
    @new_middle + gap * contrast_of_the_shadows
  end

  # A lighter middle would not leave enough room for the lights under white
  def highest_middle
    WHITE - height_of_the_lights * LEAST_CONTRAST
  end

  # How much lighter than the middle color the lights are
  def height_of_the_lights
    [@area.light_color.lightness - @old_middle, LEAST_HEIGHT].max
  end

  # 1 if the lights keep their whole contrast, less if they do not have enough room under white
  def contrast_of_the_lights
    room = WHITE - @new_middle
    [room / height_of_the_lights, 1].min
  end

  # 1 if the shadows keep their whole contrast, less if they do not have enough room above black
  def contrast_of_the_shadows
    room = @new_middle - BLACK
    [room / (@old_middle - BLACK), 1].min
  end
end
