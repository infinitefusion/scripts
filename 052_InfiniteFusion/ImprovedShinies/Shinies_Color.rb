# Feel free to change the number if you got a better result! (Don't forget to change it in Shinies_AreaFinder.rb too)
class ShinyColor
  LOOKS_THE_SAME = 0.06           # Two colors that are closer than this look the same.
  WEIGHT_OF_LIGHTNESS = 0.5       # Light fur and dark fur are the same fur: lightness counts half as much as the tint.
  ALMOST_BLACK = 0.24             # The lines of a drawing are darker than this.
  ALMOST_GREY = 0.04              # A color that is less vivid than this hardly has a tint.
  SAME_TINT = 0.5                 # Light green and dark green have the same tint, green and yellow do not.
  MOST_VIVID_MIX = 2.2            # A mix does not become more than 2.2 times as vivid.
  LEAST_VIVIDNESS = 0.0001        # Nothing can be divided by 0.

  attr_reader :lightness          # From 0, which is black, to 1, which is white.
  attr_reader :red_side           # Above 0 the color is more red, below 0 it is more green.
  attr_reader :yellow_side        # Above 0 the color is more yellow, below 0 it is more blue.

  # code: is hexa like "EE8329"
  def self.from_code(code)
    red, green, blue = code.scan(/../).map { |level| level.hex }
    from_levels(red, green, blue)
  end

  def self.from_pixel(pixel)
    from_levels(ShinyPixel.red_of(pixel), ShinyPixel.green_of(pixel), ShinyPixel.blue_of(pixel))
  end

  def self.from_levels(red, green, blue)
    lightness, red_side, yellow_side = ShinyEye.look_at(red, green, blue)
    new(lightness, red_side, yellow_side)
  end

  def initialize(lightness, red_side, yellow_side)
    @lightness = lightness
    @red_side = red_side
    @yellow_side = yellow_side
  end

  def ==(other)
    @lightness == other.lightness && @red_side == other.red_side && @yellow_side == other.yellow_side
  end

  def distance_to(other)
    lightness_gap = (@lightness - other.lightness) * WEIGHT_OF_LIGHTNESS
    red_gap = @red_side - other.red_side
    yellow_gap = @yellow_side - other.yellow_side
    Math.sqrt(lightness_gap**2 + red_gap**2 + yellow_gap**2)
  end

  def looks_like?(other)
    distance_to(other) < LOOKS_THE_SAME
  end

  def almost_black?
    @lightness < ALMOST_BLACK
  end

  # 0 for a grey, more for a bright red or a bright blue
  def vividness
    Math.hypot(@red_side, @yellow_side)
  end

  def same_tint_as?(other)
    tint_gap = Math.hypot(@red_side - other.red_side, @yellow_side - other.yellow_side)
    tint_gap < [vividness, ALMOST_GREY].max * SAME_TINT
  end

  def with_lightness(lightness)
    ShinyColor.new(lightness, @red_side, @yellow_side)
  end

  # Halfway between red and green there is a dull brown (sad reality) so the mix gets the vividness of its two colors back
  def mixed_with(other)
    vividness_of_both = (vividness + other.vividness) / 2
    halfway_to(other).with_vividness(vividness_of_both)
  end

  def halfway_to(other)
    lightness = (@lightness + other.lightness) / 2
    red_side = (@red_side + other.red_side) / 2
    yellow_side = (@yellow_side + other.yellow_side) / 2
    ShinyColor.new(lightness, red_side, yellow_side)
  end

  def with_vividness(wanted_vividness)
    times_as_vivid = wanted_vividness / [vividness, LEAST_VIVIDNESS].max
    times_as_vivid = [times_as_vivid, MOST_VIVID_MIX].min
    ShinyColor.new(@lightness, @red_side * times_as_vivid, @yellow_side * times_as_vivid)
  end

  # The same pixel in this color, as transparent as before
  def paint(pixel)
    red, green, blue = ShinyEye.levels_of(@lightness, @red_side, @yellow_side)
    ShinyPixel.join_into_one_number(red, green, blue, ShinyPixel.opacity_of(pixel))
  end
end
