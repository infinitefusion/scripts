# Unit tests for SpritesBitmapCache eviction/disposal (PR #53).
# Run with: ruby 052_Tests/test_bitmap_cache_eviction.rb
if __FILE__ == $0
  def echoln(*); end
  module Settings
    SPRITE_CACHE_MAX_NB = 4
  end
  class FakeBitmap
    attr_reader :disposed, :id
    def initialize(id); @id = id; @disposed = false; end
    def clone; FakeBitmap.new(@id); end
    def dispose; @disposed = true; end
    def disposed?; @disposed; end
  end
  class FakeSprite
    attr_reader :key
    def initialize(key); @key = key; end
  end

  root = File.expand_path("..", File.dirname(__FILE__))
  require File.join(root, "052_InfiniteFusion/Fusion/Sprites/001_PifSpriteBitmapCache.rb")

  class SpritesBitmapCache
    def get_cache_key(pif_sprite); pif_sprite.key; end
    def self.raw_cache; @@cache; end
  end

  cache = SpritesBitmapCache.new
  cache.clear
  b1 = FakeBitmap.new(1); b2 = FakeBitmap.new(2); b3 = FakeBitmap.new(3); b4 = FakeBitmap.new(4)
  cache.add(FakeSprite.new("k1"), b1)
  cache.add(FakeSprite.new("k2"), b2)
  cache.add(FakeSprite.new("k3"), b3)
  evicted_ref = SpritesBitmapCache.raw_cache["k1"]
  cache.add(FakeSprite.new("k4"), b4)
  raise "FAIL: oldest evicted bitmap was not disposed" unless evicted_ref.disposed?
  raise "FAIL: cache exceeded max size" unless SpritesBitmapCache.raw_cache.size <= Settings::SPRITE_CACHE_MAX_NB

  # Re-adding existing key disposes old bitmap
  old_k2 = SpritesBitmapCache.raw_cache["k2"]
  cache.add(FakeSprite.new("k2"), FakeBitmap.new(22))
  raise "FAIL: replaced key bitmap was not disposed" unless old_k2.disposed?

  # Clear disposes all remaining bitmaps
  remaining = SpritesBitmapCache.raw_cache.values
  cache.clear
  raise "FAIL: clear did not dispose all cached bitmaps" unless remaining.all? { |b| b.disposed? }

  puts "PASS: test_bitmap_cache_eviction (4 assertions)"
end
