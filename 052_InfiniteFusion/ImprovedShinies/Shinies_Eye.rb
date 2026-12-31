# Turns red, green and blue into what the eye sees, and back.
# This is a well-known formula, OKLab: https://bottosson.github.io/posts/oklab/
# There is nothing to change here the theory does the job
module ShinyEye
  HIGHEST_LEVEL = 255

  # The eye has three kinds of cones. What each kind receives from red, green and blue light:
  CONES_FROM_LIGHT = [
    [0.4122214708, 0.5363325363, 0.0514459929],
    [0.2119034982, 0.6806995451, 0.1073969566],
    [0.0883024619, 0.2817188376, 0.6299787005]
  ]
  LIGHT_FROM_CONES = [
    [4.0767416621, -3.3077115913, 0.2309699292],
    [-1.2684380046, 2.6097574011, -0.3413193965],
    [-0.0041960863, -0.7034186147, 1.7076147010]
  ]

  # What we see from these cones: the lightness, the red side and the yellow side of a color.
  SIGHT_FROM_CONES = [
    [0.2104542553, 0.7936177850, -0.0040720468],
    [1.9779984951, -2.4285922050, 0.4505937099],
    [0.0259040371, 0.7827717662, -0.8086757660]
  ]
  CONES_FROM_SIGHT = [
    [1, 0.3963377774, 0.2158037573],
    [1, -0.1055613458, -0.0638541728],
    [1, -0.0894841775, -1.2914855480]
  ]

  # Gives [lightness, red side, yellow side].
  def self.look_at(red, green, blue)
    light = [red, green, blue].map { |level| LIGHT_OF_LEVEL[level] }
    cones = mix(light, CONES_FROM_LIGHT).map { |cone| Math.cbrt(cone) }
    mix(cones, SIGHT_FROM_CONES)
  end

  # Gives [red, green, blue].
  def self.levels_of(lightness, red_side, yellow_side)
    cones = mix([lightness, red_side, yellow_side], CONES_FROM_SIGHT).map { |cone| cone**3 }
    mix(cones, LIGHT_FROM_CONES).map { |light| level_of_light(light) }
  end

  # Each recipe says how much of each of the three numbers to take.
  def self.mix(three_numbers, recipes)
    first, second, third = three_numbers
    recipes.map { |recipe| recipe[0] * first + recipe[1] * second + recipe[2] * third }
  end

  # On a screen, the level 128 gives much less than half of the light of the level 255. These two follow its curve.
  def self.light_of_level(level)
    part = level.to_f / HIGHEST_LEVEL
    part <= 0.04045 ? part / 12.92 : ((part + 0.055) / 1.055)**2.4
  end

  def self.level_of_light(light)
    light = light.clamp(0.0, 1.0)
    part = light <= 0.0031308 ? light * 12.92 : 1.055 * light**(1 / 2.4) - 0.055
    (part * HIGHEST_LEVEL).round
  end

  # Calculated once for all: it is much faster.
  LIGHT_OF_LEVEL = (0..HIGHEST_LEVEL).map { |level| light_of_level(level) }
end
