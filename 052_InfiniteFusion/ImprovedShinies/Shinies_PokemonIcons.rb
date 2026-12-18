# frozen_string_literal: true

class PokemonIconSprite
  def createFusionIcon()

    bodyPoke_number = getBodyID(pokemon.species)
    headPoke_number = getHeadID(pokemon.species, bodyPoke_number)

    bodyPoke = GameData::Species.get(bodyPoke_number).species
    headPoke = GameData::Species.get(headPoke_number).species

    dexNum = getDexNumberForSpecies(@pokemon.species)
    basePath = sprintf("Graphics/Pokemon/FusionIcons/icon%03d", dexNum)

    shinySuffix = ""
    shinySuffix += "_bodyShiny" if @pokemon.bodyShiny?
    shinySuffix += "_headShiny" if @pokemon.headShiny?

    fusedIconFilePath = sprintf("%s%s.png", basePath, shinySuffix)

    if File.exist?(fusedIconFilePath)
      return AnimatedBitmap.new(fusedIconFilePath)
    end

    ensureFusionIconExists
    headSprite = AnimatedBitmap.new(GameData::Species.icon_filename(headPoke, @pokemon.spriteform_head, nil, @pokemon.headShiny?))
    bodySprite = AnimatedBitmap.new(GameData::Species.icon_filename(bodyPoke, @pokemon.spriteform_body, nil, @pokemon.bodyShiny?))

    fusedIcon = Bitmap.new(headSprite.width, headSprite.height)
    fusedIcon.blt(0, 0, headSprite.bitmap, Rect.new(0, 0, headSprite.width, headSprite.height))

    y_start = (bodySprite.height / 2) + Settings::FUSION_ICON_SPRITE_OFFSET
    copy_h = bodySprite.height - y_start
    if copy_h > 0 && bodySprite.width > 0
      src_rect = Rect.new(0, y_start, bodySprite.width, copy_h)
      fusedIcon.fill_rect(src_rect, Color.new(0, 0, 0, 0))
      fusedIcon.blt(0, y_start, bodySprite.bitmap, src_rect)
    end

    headSprite.dispose
    bodySprite.dispose
    fusedIcon.save_to_png(fusedIconFilePath)
    fusedIcon.dispose
    return AnimatedBitmap.new(fusedIconFilePath)
  end
end