# Lends the shiny colors of one half to the largest areas of the other half:
# the first color goes to the largest area, the second one to the next area...
class ShinyLender
  def initialize(lent_shades, areas)
    @lent_shades = lent_shades
    @areas = areas
  end

  # Gives { color => new color }
  def new_colors
    new_colors = {}
    @lent_shades.zip(large_areas).each do |shade, area|
      new_colors.merge!(ShinyLentColor.new(shade.shiny, area).new_colors) if area
    end
    new_colors
  end

  private

  def large_areas
    areas = areas_joined_by_tint.reject { |area| area.detail? }
    from_large_to_small(areas)
  end

  # The light green and the dark green of a drawing get the same lent color: the smaller area joins the larger one
  def areas_joined_by_tint
    joined_areas = []
    from_large_to_small(@areas).each { |area| join_or_add(area, joined_areas) }
    joined_areas
  end

  def join_or_add(area, joined_areas)
    place = joined_areas.index { |larger_area| larger_area.middle_color.same_tint_as?(area.middle_color) }
    if place
      joined_areas[place] = joined_areas[place].joined_with(area)
    else
      joined_areas << area
    end
  end

  def from_large_to_small(areas)
    areas.sort_by { |area| -area.size }
  end
end
