# What SHINY_ZONES says about a Pokemon: its zones, and the shades that it lends to its fusions
class ShinyPalette
  TITLE_OF_THE_LENT_SHADES = :lends
  USUAL_AND_SHINY_CODES = /(\h{6})\s*>\s*#?(\h{6})/      # Finds EE8329 and 837B94 in "#EE8329 > #837B94"

  attr_reader :zones
  attr_reader :zones_that_change
  attr_reader :large_zones
  attr_reader :lent_shades

  # names: [:PIKACHU], or three names for a triple fusion, which has the colors of its three Pokemon
  # Each palette is read only once
  def self.of(names)
    @palettes_already_read ||= {}
    @palettes_already_read[names] ||= new(names)
  end

  def initialize(names)
    @zones = []
    @lent_shades = []
    names.each { |name| read_the_lines_of(name) }
    @zones_that_change = @zones.select { |zone| zone.changes? }
    @large_zones = @zones.select { |zone| lends_a_shade_of?(zone) }
  end

  def known?
    @zones.any?
  end

  private

  def read_the_lines_of(name)
    lines = SHINY_ZONES[name] || {}
    lines.each { |title, codes| read_a_line(title, codes) }
  end

  def read_a_line(title, codes)
    shades = read_the_shades(codes)
    if title == TITLE_OF_THE_LENT_SHADES
      @lent_shades += shades
    elsif shades.any?
      @zones << ShinyZone.new(shades)
    end
  end

  def read_the_shades(codes)
    codes.scan(USUAL_AND_SHINY_CODES).map do |usual_code, shiny_code|
      ShinyShade.new(ShinyColor.from_code(usual_code), ShinyColor.from_code(shiny_code))
    end
  end

  # A Pokemon lends the shades of its large zones
  def lends_a_shade_of?(zone)
    zone.shades.any? { |shade| @lent_shades.include?(shade) }
  end
end
