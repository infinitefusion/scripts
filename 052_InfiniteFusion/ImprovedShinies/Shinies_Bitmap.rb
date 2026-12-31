# A Sprite of the game
class Bitmap
  ONE_NUMBER_PER_PIXEL = "V*"       # FunFact: In Ruby V is a number made of four bytes and * takes them all

  def shine(head, body, head_shiny, body_shiny)
    drawing = ShinyDrawing.new(read_pixels)
    painter = ShinyPainter.new(drawing, head, body)
    shiny_colors = painter.shiny_colors(head_shiny, body_shiny)
    copy_with_pixels(drawing.repaint(shiny_colors))
  end

  def copy_with_pixels(pixels)
    copy = Bitmap.new(width, height)
    copy.write_pixels(pixels)
    copy
  end

  # From left -> right and top -> bottom
  def read_pixels
    return read_pixels_one_by_one unless respond_to?(:raw_data)
    raw_data.unpack(ONE_NUMBER_PER_PIXEL)
  end

  def write_pixels(pixels)
    return write_pixels_one_by_one(pixels) unless respond_to?(:raw_data=)
    self.raw_data = pixels.pack(ONE_NUMBER_PER_PIXEL)
  end

  # FallBack that's much slower but only for a version of the game that cannot read all the pixels at once (hi Ruby 2.7)
  def read_pixels_one_by_one
    Array.new(width * height) { |place| read_pixel(place % width, place / width) }
  end

  def write_pixels_one_by_one(pixels)
    pixels.each_with_index { |pixel, place| write_pixel(place % width, place / width, pixel) }
  end

  def read_pixel(x, y)
    color = get_pixel(x, y)
    ShinyPixel.join_into_one_number(color.red.to_i, color.green.to_i, color.blue.to_i, color.alpha.to_i)
  end

  def write_pixel(x, y, pixel)
    return if ShinyPixel.invisible?(pixel)
    red, green, blue, opacity = ShinyPixel.split_into_four_numbers(pixel)
    set_pixel(x, y, Color.new(red, green, blue, opacity))
  end
end
