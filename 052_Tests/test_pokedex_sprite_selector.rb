# Unit tests for Pokedex sprite selector I/O & sheet cache (PR #56).
# Run with: ruby 052_Tests/test_pokedex_sprite_selector.rb
if __FILE__ == $0
  require "tmpdir"
  root = File.expand_path("..", File.dirname(__FILE__))

  def assert_eq(expected, actual, msg)
    raise "FAIL: #{msg} (expected #{expected.inspect}, got #{actual.inspect})" unless expected == actual
  end

  # 1. PokedexUtils case-insensitive Dir.entries lookup
  module Settings
    CUSTOM_BASE_SPRITES_FOLDER = ""
    CUSTOM_BATTLERS_FOLDER_INDEXED = ""
  end
  def getAltLettersList; ["a", "b"]; end
  def getLocalSpriteID(path); File.basename(path, ".png"); end
  require File.join(root, "052_InfiniteFusion/Gameplay/Pokedex/PokedexUtils.rb")
  helper = PokedexUtils.new if defined?(PokedexUtils)

  Dir.mktmpdir do |dir|
    base_dir = File.join(dir, "base")
    fusion_dir = File.join(dir, "fusion", "1")
    Dir.mkdir(base_dir); Dir.mkdir(File.join(dir, "fusion")); Dir.mkdir(fusion_dir)
    File.open(File.join(base_dir, "25.png"), "w") {}
    File.open(File.join(base_dir, "25A.png"), "w") {}
    File.open(File.join(fusion_dir, "1.2.png"), "w") {}
    File.open(File.join(fusion_dir, "1.2b.png"), "w") {}
    Settings.send(:remove_const, :CUSTOM_BASE_SPRITES_FOLDER)
    Settings.const_set(:CUSTOM_BASE_SPRITES_FOLDER, base_dir)
    Settings.send(:remove_const, :CUSTOM_BATTLERS_FOLDER_INDEXED)
    Settings.const_set(:CUSTOM_BATTLERS_FOLDER_INDEXED, File.join(dir, "fusion"))
    if helper
      assert_eq([File.join(base_dir, "25A.png"), File.join(base_dir, "25.png")].map { |p| "local_#{p}" }, helper.getLocalBaseSpriteAlts(25), "base alts case-insensitive")
      assert_eq([File.join(fusion_dir, "1.2b.png"), File.join(fusion_dir, "1.2.png")].map { |p| "local_#{p}" }, helper.getLocalFusionSpriteAlts(1, 2), "fusion alts case-insensitive")
    end
  end

  # 2. UI_Pokedex_SpritesPage reuses @creditsOverlaySprite and pbEndScene disposes it
  sp_src = File.read(File.join(root, "052_InfiniteFusion/Gameplay/Pokedex/UI_Pokedex_SpritesPage.rb"))
  entry_src = File.read(File.join(root, "016_UI/Pokedex/004_UI_Pokedex_Entry.rb"))
  raise "FAIL: showSpriteCredits should clear instead of recreate" unless sp_src.include?("@creditsOverlay.clear")
  raise "FAIL: pbEndScene should dispose @creditsOverlaySprite" unless entry_src.include?("@creditsOverlaySprite.dispose")
  raise "FAIL: pbEndScene should clear BaseSpriteExtracter sheet cache" unless entry_src.include?("clear_sheet_cache")

  # 3. BaseSpriteExtracter 1-slot spritesheet cache
  ext_src = File.read(File.join(root, "052_InfiniteFusion/Fusion/Sprites/BaseSpriteExtracter.rb"))
  raise "FAIL: missing get_cached_spritesheet_bitmap" unless ext_src.include?("def get_cached_spritesheet_bitmap")
  raise "FAIL: missing clear_sheet_cache" unless ext_src.include?("def clear_sheet_cache")

  puts "PASS: test_pokedex_sprite_selector"
end
