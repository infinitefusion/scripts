# The icons of the PC.
class PokemonBoxIcon
  def createFusionIcon(species, spriteform_head = nil, spriteform_body = nil, bodyShiny = false, headShiny = false)
    ShinyFusionIcon.new(
      species: species,
      head_form: spriteform_head,
      body_form: spriteform_body,
      head_shiny: headShiny,
      body_shiny: bodyShiny
    ).picture
  end
end
