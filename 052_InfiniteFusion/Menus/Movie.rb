class Movie
  attr_reader :finished

  def initialize(framesPath, bgm, maxFrame = 1000, canStopEarly=false)
    @currentFrame = 1
    @initialTime = nil
    @timeElapsed = nil
    @maxFrame = maxFrame
    @framesPath = framesPath
    @bgm = bgm
    @canStopEarly = canStopEarly
    @finished=false
  end

  def play(imageNumber = 12)
    @finished=false
    @currentFrame = 1
    @initialTime = Time.now
    @timeElapsed = Time.now

    pbBGMPlay(@bgm)
    while (@currentFrame <= @maxFrame)# && !(@canStopEarly && Input::ACTION))
      if Input.trigger?(Input::C)

      end
      frame = sprintf(@framesPath, @currentFrame)
      picture = Game_Picture.new(imageNumber)
      picture.show(frame, 0, 0, 0, 100, 100, 255, 0)
      pbWait(Graphics.frame_rate / 20)
      picture.erase
      @currentFrame += 1
    end
    @finished=true
    pbBGMStop
  end

  def playInViewPort(viewport)
    @finished=false
    @currentFrame = 1
    @initialTime = Time.now
    @timeElapsed = Time.now

    pbBGMPlay(@bgm)
    picture = Sprite.new(viewport)
    picture.visible = true
    wait_frames = [Graphics.frame_rate / 20, 1].max
    skipped = false
    while (@currentFrame <= @maxFrame) && !skipped
      frame = sprintf(@framesPath, @currentFrame)
      old_bmp = picture.bitmap
      resolved = pbResolveBitmap(frame)
      picture.bitmap = resolved ? Bitmap.new(resolved) : nil
      old_bmp.dispose if old_bmp && !old_bmp.disposed?
      wait_frames.times do
        Graphics.update
        Input.update
        if @canStopEarly && (Input.trigger?(Input::USE) || Input.trigger?(Input::ACTION) ||
                             Input.trigger?(Input::BACK) || Input.trigger?(Input::SPECIAL))
          skipped = true
          break
        end
      end
      @currentFrame += 1
    end
    picture.bitmap.dispose if picture.bitmap && !picture.bitmap.disposed?
    picture.dispose
    @finished=true
    pbBGMStop
  end

  # not really necessary I think
  # def pbAutoregulador()
  #   hora_inicio = $game_variables[VARIABLE_TIME_INITIAL]
  #   hora_actual = Time.now
  #   diferencia = (hora_actual - hora_inicio) * 20 #20 frames corresponde a 1 seg
  #   #Redondeo
  #   diferencia_entera = diferencia.to_i
  #
  #   diferencia_entera = diferencia_entera.to_f
  #
  #   if diferencia - diferencia_entera >= 0.5
  #     diferencia_entera = diferencia_entera + 1
  #   end
  #
  #   $game_variables[VARIABLE_CURRENT_FRAME] = diferencia_entera.to_int
  #
  #   $game_variables[VARIABLE_TIME_ELAPSED] = Time.now
  #
  #   return $game_variables[VARIABLE_CURRENT_FRAME]
  # end

end
