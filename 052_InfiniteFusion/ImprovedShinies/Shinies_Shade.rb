# A usual color of a Pokemon and its shiny color: "#EE8329 > #837B94" in SHINY_ZONES
class ShinyShade
  attr_reader :usual, :shiny

  def initialize(usual, shiny)
    @usual = usual
    @shiny = shiny
  end

  def ==(other)
    @usual == other.usual && @shiny == other.shiny
  end

  def changes?
    !@usual.looks_like?(@shiny)
  end
end
