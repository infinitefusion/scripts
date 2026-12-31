# Finds the shiny color of each color of a drawing
class ShinyPainter
  # head and body are their palettes
  def initialize(drawing, head, body)
    @drawing = drawing
    @head = head
    @body = body
    @areas = ShinyAreaFinder.new(drawing, head, body).areas
  end

  # Gives { color => shiny color }
  def shiny_colors(head_shiny, body_shiny)
    return colors_from(@head) unless body_shiny
    return colors_from(@body) unless head_shiny
    mix(colors_from(@head), colors_from(@body))
  end

  private

  def colors_from(shiny_half)
    ShinyHalf.new(shiny_half, @drawing, @areas).shiny_colors
  end

  # A color that both halves change becomes the mix of its two shiny colors
  def mix(head_colors, body_colors)
    head_colors.merge(body_colors) { |color, from_the_head, from_the_body| from_the_head.mixed_with(from_the_body) }
  end
end
