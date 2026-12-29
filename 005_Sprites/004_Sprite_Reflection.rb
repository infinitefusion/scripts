#===============================================================================
#
#===============================================================================
class Sprite_Reflection
  attr_reader :visible

  # All values are in source pixels, measured upwards from the bottom of the
  # character's frame (the feet). Transparent padding counts towards them.
  CUT_HEIGHT  = 8    # Rows that are completely hidden
  FADE_HEIGHT = 16   # Rows above those that fade in gradually
  FADE_STEP   = 2    # Height of each fade band (smaller = smoother, more sprites)
  SURF_Y_SHIFT = 24
  OW_POKEMON_SWIMMING_Y_SHIFT = 32
  OPACITY = 0.5
  LAYER_PADDING = 32

  def initialize(parent_sprite, viewport = nil)
    @parent_sprite = parent_sprite
    @sprites = []
    @height = 0
    @fixedheight = false
    if @parent_sprite.character && @parent_sprite.character != $game_player &&
      @parent_sprite.character.name[/reflection\((\d+)\)/i]
      @height = $~[1].to_i || 0
      @fixedheight = true
    end
    @viewport = viewport
    @disposed = false
    update
  end

  def dispose
    return if @disposed
    dispose_sprites
    @parent_sprite = nil
    @disposed = true
  end

  def disposed?
    return @disposed
  end

  def event
    return @parent_sprite.character
  end

  def visible=(value)
    @visible = value
    @sprites.each { |sprite| sprite.visible = value if !sprite.disposed? }
  end

  def update
    return if disposed?
    if !@parent_sprite.visible
      # Just-in-time disposal of sprites
      dispose_sprites
      return
    end

    x = @parent_sprite.x - (@parent_sprite.ox * TilemapRenderer::ZOOM_X)
    y = @parent_sprite.y - (@parent_sprite.oy * TilemapRenderer::ZOOM_Y)
    y -= Game_Map::TILE_HEIGHT * TilemapRenderer::ZOOM_Y if event.character_name[/offset/i]
    @height = $PokemonGlobal.bridge if !@fixedheight
    y += @height * TilemapRenderer::ZOOM_Y * Game_Map::TILE_HEIGHT / 2

    if event == $game_player && $PokemonGlobal.surfing
      y -= SURF_Y_SHIFT * TilemapRenderer::ZOOM_Y
    end
    if event.is_a?(OverworldPokemonEvent) && event.is_swimming
      y -= OW_POKEMON_SWIMMING_Y_SHIFT * TilemapRenderer::ZOOM_Y
    end

    src = @parent_sprite.src_rect
    if @parent_sprite.respond_to?(:reflection_layers)
      bitmap  = compose_layers
      region  = bitmap.rect
      padding = LAYER_PADDING
    else
      bitmap  = @parent_sprite.bitmap
      region  = src
      padding = 0
    end
    width  = region.width
    height = region.height

    sprite_x = x + ((src.width / 2) * TilemapRenderer::ZOOM_X)
    sprite_y = y + ((src.height + (src.height / 2)) * TilemapRenderer::ZOOM_Y)
    ox = width / 2
    oy = (src.height / 2) - 2 + padding   # Hard-coded 2 pixel shift up
    oy -= event.bob_height * 2
    z = @parent_sprite.groundY - (Graphics.height / 2)
    z -= 1000   # Still water is -2000, map is 0 and above
    z += 1 if event == $game_player
    zoom_x = @parent_sprite.zoom_x
    if Settings::ANIMATE_REFLECTIONS
      zoom_x += 0.05 * zoom_x * Math.sin(2 * Math::PI * System.uptime)
    end

    bands = fade_bands(height)
    # Just-in-time creation of sprites
    @sprites.pop.dispose while @sprites.length > bands.length
    @sprites.push(Sprite.new(@viewport)) while @sprites.length < bands.length

    bands.each_with_index do |(from_feet, band_height, alpha), i|
      top = height - from_feet - band_height   # Row within the frame
      sprite = @sprites[i]
      sprite.bitmap = bitmap
      sprite.src_rect.set(region.x, region.y + top, width, band_height)
      sprite.x      = sprite_x
      sprite.y      = sprite_y
      sprite.ox     = ox
      sprite.oy     = oy - top   # Keeps every band lined up with the others
      sprite.z      = z
      sprite.zoom_x = zoom_x
      sprite.zoom_y = @parent_sprite.zoom_y
      sprite.angle  = 180.0
      sprite.mirror = true
      sprite.tone   = @parent_sprite.tone
      if @height > 0
        @color_bridge ||= Color.new(48, 96, 160, 255)   # Dark still water
        sprite.color   = @color_bridge
        sprite.opacity = @parent_sprite.opacity * alpha * OPACITY
        sprite.visible = !Settings::TIME_SHADING   # Can't time-tone a colored sprite
      else
        @color_water ||= Color.new(224, 224, 224, 96)
        sprite.color   = @color_water
        sprite.opacity = @parent_sprite.opacity * 3 * alpha * OPACITY / 4
        sprite.visible = true
      end
    end
  end

  private

  def dispose_sprites
    @sprites.each { |sprite| sprite.dispose if !sprite.disposed? }
    @sprites.clear
    @canvas.dispose if @canvas && !@canvas.disposed?
    @canvas = nil
  end

  # Draws the player and everything worn or ridden into a single bitmap
  def compose_layers
    src = @parent_sprite.src_rect
    w = src.width + (LAYER_PADDING * 2)
    h = src.height + LAYER_PADDING   # No padding below the feet
    if !@canvas || @canvas.width != w || @canvas.height != h
      @canvas.dispose if @canvas
      @canvas = Bitmap.new(w, h)
    end
    @canvas.clear
    @parent_sprite.reflection_layers.each do |layer|
      next if layer.disposed? || !layer.bitmap || layer.bitmap.disposed?
      next if !layer.visible || layer.opacity == 0
      dx = (layer.x - @parent_sprite.x) / TilemapRenderer::ZOOM_X + @parent_sprite.ox - layer.ox
      dy = (layer.y - @parent_sprite.y) / TilemapRenderer::ZOOM_Y + @parent_sprite.oy - layer.oy
      @canvas.blt(LAYER_PADDING + dx.round, LAYER_PADDING + dy.round, layer.bitmap, layer.src_rect)
    end
    return @canvas
  end

  # Returns [distance from the feet, band height, opacity multiplier] for each
  # slice. The feet are the bottom of the frame and the top of the reflection.
  def fade_bands(frame_height)
    bands = []
    top = [CUT_HEIGHT, frame_height].min
    fade_end = [CUT_HEIGHT + FADE_HEIGHT, frame_height].min
    steps = (FADE_HEIGHT.to_f / FADE_STEP).ceil
    step = 1
    while top < fade_end
      band_height = [FADE_STEP, fade_end - top].min
      bands.push([top, band_height, step.to_f / (steps + 1)])
      top += band_height
      step += 1
    end
    # The rest of the sprite, at full strength
    bands.push([top, frame_height - top, 1.0]) if top < frame_height
    return bands
  end
end