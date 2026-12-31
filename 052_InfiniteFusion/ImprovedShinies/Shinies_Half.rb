# The shiny half of a fusion, its head or its body: it gives its shiny colors to the drawing
class ShinyHalf
  EASY_TO_SEE = 0.25        # The shiny is easy to see when it changes more pixels than a quarter of the other half
  CLOSE_TINT = 0.75         # Red and orange are close, red and yellow are not. The higher it is, the more tints are close

  def initialize(palette, drawing, areas)
    @palette = palette
    @drawing = drawing
    @own_areas = areas.select { |area| palette.zones.include?(area.zone) }
    @other_areas = (areas - @own_areas).reject { |area| area.line? }
    @shiny_colors = {}
  end

  # Gives { color => shiny color }
  def shiny_colors
    paint_its_own_areas
    lend_its_colors unless easy_to_see?
    paint_the_areas_that_look_like_it
    @shiny_colors
  end

  private

  def paint_its_own_areas
    @own_areas.each { |area| paint(area, area.zone) }
  end

  def paint(area, zone)
    area.colors.each { |color| @shiny_colors[color] = zone.shiny_color_of(color) }
  end

  # Some drawings mostly have the colors of one half: nobody would see that the other half is shiny
  def easy_to_see?
    size_of_the_other_half = @other_areas.sum { |area| area.size }
    number_of_new_pixels > size_of_the_other_half * EASY_TO_SEE
  end

  def number_of_new_pixels
    new_colors = @shiny_colors.select { |color, shiny_color| looks_new?(color, shiny_color) }
    @drawing.number_of_pixels_in(new_colors.keys)
  end

  # Nobody notices a black line that becomes dark grey
  def looks_new?(color, shiny_color)
    return false if color.almost_black? && shiny_color.almost_black?
    !color.looks_like?(shiny_color)
  end

  def lend_its_colors
    lender = ShinyLender.new(@palette.lent_shades, @other_areas)
    @shiny_colors.merge!(lender.new_colors)
  end

  def paint_the_areas_that_look_like_it
    areas_not_painted_yet.each do |area|
      zone = closest_zone_to(area)
      paint(area, zone) if zone && looks_like?(area, zone)
    end
  end

  def areas_not_painted_yet
    @other_areas.reject { |area| @shiny_colors.key?(area.middle_color) }
  end

  def closest_zone_to(area)
    zones_to_compare_with(area).min_by { |zone| area.distance_to(zone) }
  end

  # A small zone, like the eyes, can look like a detail of the drawing, but not like a large area
  def zones_to_compare_with(area)
    return @palette.zones_that_change if area.detail?
    @palette.large_zones
  end

  # The more vivid the area is, the further the zone can be: a grey only looks like a grey
  def looks_like?(area, zone)
    longest_distance = [ShinyColor::LOOKS_THE_SAME, area.vividness * CLOSE_TINT].max
    area.distance_to(zone) < longest_distance
  end
end
