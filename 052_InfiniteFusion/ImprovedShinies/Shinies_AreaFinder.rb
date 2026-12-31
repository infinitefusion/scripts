# Cuts a drawing into areas: each color goes to the zone of the head or of the body that it looks like
class ShinyAreaFinder
  DOUBT_ABOUT_THE_BODY = 0.03     # Artists mostly use the colors of the head (that the fix of the V1). The higher it is, the less the body gets
  ABOUT_AS_CLOSE = 1.5            # A color hesitates between its closest zone and those up to 1.5 times as far

  # head and body are their palettes.
  def initialize(drawing, head, body)
    @drawing = drawing
    @head = head
    @every_zone = (head.zones + body.zones).uniq
  end

  def areas
    find_the_close_zones_of_each_color
    measure_each_zone
    colors_of_each_zone = @drawing.colors.group_by { |color| best_zone_for(color) }
    colors_of_each_zone.map { |zone, colors| ShinyArea.new(@drawing, zone, colors) }
  end

  private

  def find_the_close_zones_of_each_color
    @close_zones = @drawing.colors.to_h { |color| [color, zones_close_to(color)] }
  end

  def zones_close_to(color)
    distances = @every_zone.to_h { |zone| [zone, distance_between(color, zone)] }
    longest_distance = distances.values.min * ABOUT_AS_CLOSE
    close_zones = @every_zone.select { |zone| distances[zone] <= longest_distance }
    close_zones.sort_by { |zone| distances[zone] }
  end

  def distance_between(color, zone)
    distance = zone.distance_to(color)
    distance += DOUBT_ABOUT_THE_BODY unless @head.zones.include?(zone)
    distance
  end

  def measure_each_zone
    @size_of_zone = Hash.new(0)
    @drawing.colors.each { |color| @size_of_zone[closest_zone_to(color)] += @drawing.number_of_pixels(color) }
  end

  def closest_zone_to(color)
    @close_zones[color].first
  end

  def best_zone_for(color)
    return closest_zone_to(color) if color.almost_black?
    zones = close_zones_that_change(color)
    zones = @close_zones[color] if zones.empty?
    largest_of(zones)
  end

  def close_zones_that_change(color)
    @close_zones[color].select { |zone| zone.changes_the_color?(color) }
  end

  def largest_of(zones)
    zones.max_by { |zone| @size_of_zone[zone] }
  end
end
