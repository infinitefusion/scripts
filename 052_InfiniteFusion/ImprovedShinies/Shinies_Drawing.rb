# The colors of a picture, and how many pixels have each of them
class ShinyDrawing
  attr_reader :size

  # pixels: every pixel of the picture, as a number. ShinyPixel says what is in this number
  def initialize(pixels)
    @pixels = pixels
    @count_of_pixel = pixels.tally        # { pixel => how many times it is in the picture }
    @color_of_pixel = visible_pixels.to_h { |pixel| [pixel, ShinyColor.from_pixel(pixel)] }
    @count_of_color = visible_pixels.to_h { |pixel| [@color_of_pixel[pixel], @count_of_pixel[pixel]] }
    @size = number_of_pixels_in(colors)
  end

  def colors
    @count_of_color.keys
  end

  def number_of_pixels(color)
    @count_of_color[color]
  end

  def number_of_pixels_in(colors)
    colors.sum { |color| number_of_pixels(color) }
  end

  # Gives every pixel of the picture in its new color. new_colors: { color => new color }
  def repaint(new_colors)
    new_pixels = different_pixels.to_h { |pixel| [pixel, repaint_pixel(pixel, new_colors)] }
    replace_every_pixel(new_pixels)
  end

  private

  def different_pixels
    @count_of_pixel.keys
  end

  def visible_pixels
    different_pixels.reject { |pixel| ShinyPixel.invisible?(pixel) }
  end

  def repaint_pixel(pixel, new_colors)
    color = @color_of_pixel[pixel]
    return pixel unless new_colors.key?(color)
    new_colors[color].paint(pixel)
  end

  # The same as @pixels.map { |pixel| new_pixels[pixel] }, but faster (like very fast)
  def replace_every_pixel(new_pixels)
    @pixels.map(&new_pixels)
  end
end
