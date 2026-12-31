# The icon of a fusion: the icon of its head, with the bottom of the icon of its body
# It is drawn only once, then it stays in the folder of the icons
class ShinyFusionIcon
  FOLDER = "Graphics/Pokemon/FusionIcons"

  def initialize(species:, head_form:, body_form:, head_shiny:, body_shiny:)
    @species = species
    @head_form = head_form
    @body_form = body_form
    @head_shiny = head_shiny
    @body_shiny = body_shiny
  end

  def picture
    draw_the_file unless File.exist?(file)
    AnimatedBitmap.new(file)
  end

  private

  # Like Graphics/Pokemon/FusionIcons/icon3462_headShiny.png
  def file
    dex_number = getDexNumberForSpecies(@species)
    "#{FOLDER}/icon#{dex_number}#{shiny_suffix}.png"
  end

  def shiny_suffix
    suffix = ""
    suffix += "_bodyShiny" if @body_shiny
    suffix += "_headShiny" if @head_shiny
    suffix
  end

  def draw_the_file
    icon = copy_of(icon_of_the_head)
    paste_the_bottom_of(icon_of_the_body, icon)
    icon.save_to_png(file)
  end

  def icon_of_the_head
    head_number = getHeadID(@species, getBodyID(@species))
    icon_of(head_number, @head_form, @head_shiny)
  end

  def icon_of_the_body
    body_number = getBodyID(@species)
    icon_of(body_number, @body_form, @body_shiny)
  end

  def icon_of(dex_number, form, shiny)
    species = GameData::Species.get(dex_number).species
    path = GameData::Species.icon_filename(species, form, nil, shiny)
    AnimatedBitmap.new(path).bitmap
  end

  def copy_of(icon)
    copy = Bitmap.new(icon.width, icon.height)
    copy.blt(0, 0, icon, icon.rect)
    copy
  end

  def paste_the_bottom_of(body_icon, icon)
    top = body_icon.height / 2 + Settings::FUSION_ICON_SPRITE_OFFSET
    bottom = Rect.new(0, top, body_icon.width, body_icon.height - top)
    icon.clear_rect(bottom)
    icon.blt(0, top, body_icon, bottom)
  end
end
