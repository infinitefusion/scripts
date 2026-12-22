# Unit tests for Movie frame disposal & POSIX intro path (PR #49).
# Run with: ruby 052_Tests/test_movie_and_intro.rb
if __FILE__ == $0
  root = File.expand_path("..", File.dirname(__FILE__))
  intro_src = File.read(File.join(root, "052_InfiniteFusion/Menus/IntroScreen.rb"))
  raise "FAIL: IntroScreen.rb still has backslashes" if intro_src.include?("Graphics\\\\Pictures\\\\Intro")
  raise "FAIL: IntroScreen.rb missing POSIX path" unless intro_src.include?("Graphics/Pictures/Intro/INTRO-%03d")

  $created_bitmaps = []
  $created_sprites = []
  class Bitmap
    attr_reader :disposed
    def initialize(path); @path = path; @disposed = false; $created_bitmaps << self; end
    def dispose; @disposed = true; end
    def disposed?; @disposed; end
  end
  class Sprite
    attr_accessor :bitmap, :visible
    attr_reader :disposed
    def initialize(_vp = nil); @disposed = false; $created_sprites << self; end
    def dispose; @disposed = true; end
    def disposed?; @disposed; end
  end
  module Graphics
    def self.frame_rate; 20; end
    def self.update; end
  end
  module Input
    USE = :C; ACTION = :A; BACK = :B; SPECIAL = :X; C = :C
    @ticks = 0; @skip_at = nil
    def self.reset(skip_at = nil); @ticks = 0; @skip_at = skip_at; end
    def self.update; @ticks += 1; end
    def self.trigger?(k); @skip_at && @ticks >= @skip_at && k == USE; end
  end
  def pbResolveBitmap(path); path; end
  def pbBGMPlay(*); end
  def pbBGMFade(*); end
  def pbBGMStop(*); end
  def pbWait(n); n.times { Graphics.update }; end

  require File.join(root, "052_InfiniteFusion/Menus/Movie.rb")

  # Full playback disposes every frame bitmap and the sprite
  $created_bitmaps.clear; $created_sprites.clear; Input.reset(nil)
  m = Movie.new("frame-%02d", nil, 5, true)
  m.playInViewPort(nil)
  raise "FAIL: not all bitmaps disposed" unless $created_bitmaps.all? { |b| b.disposed? }
  raise "FAIL: sprite not disposed" unless $created_sprites.all? { |s| s.disposed? }

  # Early skip exits promptly and still disposes bitmap & sprite
  $created_bitmaps.clear; $created_sprites.clear; Input.reset(2)
  m2 = Movie.new("frame-%02d", nil, 20, true)
  m2.playInViewPort(nil)
  raise "FAIL: early skip did not stop early" unless $created_bitmaps.length < 20
  raise "FAIL: early skip leaked bitmap" unless $created_bitmaps.all? { |b| b.disposed? }
  raise "FAIL: early skip leaked sprite" unless $created_sprites.all? { |s| s.disposed? }

  puts "PASS: test_movie_and_intro (7 assertions)"
end
