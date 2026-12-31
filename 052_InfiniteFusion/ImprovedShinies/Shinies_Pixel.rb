# A pixel is one big number that holds four small ones, from 0 to 255: its red, its green, its blue and its opacity
# It works like 4321, where the 1 counts for one, the 2 for ten, the 3 for a hundred and the 4 for a thousand
module ShinyPixel
  LEVELS = 256
  WEIGHT_OF_RED = 1
  WEIGHT_OF_GREEN = LEVELS
  WEIGHT_OF_BLUE = LEVELS * LEVELS
  WEIGHT_OF_OPACITY = LEVELS * LEVELS * LEVELS

  def self.join_into_one_number(red, green, blue, opacity)
    red * WEIGHT_OF_RED + green * WEIGHT_OF_GREEN + blue * WEIGHT_OF_BLUE + opacity * WEIGHT_OF_OPACITY
  end

  def self.split_into_four_numbers(pixel)
    [red_of(pixel), green_of(pixel), blue_of(pixel), opacity_of(pixel)]
  end

  def self.red_of(pixel)
    pixel / WEIGHT_OF_RED % LEVELS
  end

  def self.green_of(pixel)
    pixel / WEIGHT_OF_GREEN % LEVELS
  end

  def self.blue_of(pixel)
    pixel / WEIGHT_OF_BLUE % LEVELS
  end

  def self.opacity_of(pixel)
    pixel / WEIGHT_OF_OPACITY % LEVELS
  end

  def self.invisible?(pixel)
    opacity_of(pixel) == 0
  end
end
