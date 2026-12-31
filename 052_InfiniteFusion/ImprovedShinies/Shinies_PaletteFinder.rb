# Finds the palette of the head and the palette of the body, from the number of a Pokemon
module ShinyPaletteFinder
  NO_POKEMON = 0

  def self.head_of(dex_number)
    return palette_of_the_whole(dex_number) unless isFusion(dex_number)
    body_number = getBodyID(dex_number)
    head_number = getHeadID(dex_number, body_number)
    palette_of_one_pokemon(head_number)
  end

  def self.body_of(dex_number)
    return palette_of_the_whole(dex_number) unless isFusion(dex_number)
    body_number = getBodyID(dex_number)
    palette_of_one_pokemon(body_number)
  end

  # A Pokemon that is not a fusion of two has the same palette for its head and for its body
  def self.palette_of_the_whole(dex_number)
    return palette_of_a_triple_fusion(dex_number) if isTripleFusion?(dex_number)
    palette_of_one_pokemon(dex_number)
  end

  def self.palette_of_one_pokemon(dex_number)
    ShinyPalette.of([name_of(dex_number)])
  end

  def self.palette_of_a_triple_fusion(dex_number)
    names = numbers_of_the_three_pokemon(dex_number).map { |number| name_of(number) }
    ShinyPalette.of(names)
  end

  # GameData::Species.get does not know the numbers of the triple fusions, but GameData::Species::DATA does
  def self.numbers_of_the_three_pokemon(dex_number)
    triple_fusion = GameData::Species::DATA[dex_number]
    return [] unless triple_fusion
    get_triple_fusion_components(triple_fusion) - [NO_POKEMON]
  end

  # Its name in the game and in SHINY_ZONES, like :PIKACHU
  def self.name_of(dex_number)
    GameData::Species.get(dex_number).species
  end
end
