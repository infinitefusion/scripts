# An area is a part of a drawing: all the colors that look like the same zone of a Pokemon.
class ShinyArea
  DETAIL = 0.1        # An area that is smaller than a tenth of the sprite => eyes, claws, mouth...

  attr_reader :zone, :colors, :size

  def initialize(drawing, zone, colors)
    @drawing = drawing
    @zone = zone
    @colors = colors
    @size = drawing.number_of_pixels_in(colors)
  end

  def detail?
    @size < @drawing.size * DETAIL
  end

  # The outline
  def line?
    middle_color.almost_black?
  end

  # Half of its pixels are darker.
  def middle_color
    pixels_from_dark_to_light[@size / 2]
  end

  # Nine out of ten of its pixels are darker.
  def light_color
    pixels_from_dark_to_light[@size * 9 / 10]
  end

  def vividness
    average { |color| color.vividness }
  end

  def distance_to(zone)
    average { |color| zone.distance_to(color) }
  end

  def joined_with(other)
    ShinyArea.new(@drawing, @zone, @colors + other.colors)
  end

  private

  def pixels_from_dark_to_light
    @pixels_from_dark_to_light ||= colors_from_dark_to_light.flat_map { |color| [color] * @drawing.number_of_pixels(color) }
  end

  def colors_from_dark_to_light
    @colors.sort_by { |color| color.lightness }
  end

  def average
    total = @colors.sum { |color| yield(color) * @drawing.number_of_pixels(color) }
    total / @size
  end
end
