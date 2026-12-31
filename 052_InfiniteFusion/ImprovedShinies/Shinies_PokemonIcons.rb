# The icons of the party.
class PokemonIconSprite
  def createFusionIcon
    ShinyFusionIcon.new(
      species: @pokemon.species,
      head_form: @pokemon.spriteform_head,
      body_form: @pokemon.spriteform_body,
      head_shiny: @pokemon.headShiny?,
      body_shiny: @pokemon.bodyShiny?
    ).picture
  end
end
