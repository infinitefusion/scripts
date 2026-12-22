# Unit tests for sprite list .rxdata cache & lazy battle anims (PR #48).
# Run with: ruby 052_Tests/test_sprite_list_cache.rb
if __FILE__ == $0
  require "tmpdir"
  require "fileutils"
  def echoln(*); end
  def load_data(path); File.open(path, "rb") { |f| Marshal.load(f) }; end
  class FakeTemp
    attr_accessor :custom_sprites_list, :base_sprites_list
    def initialize; @custom_sprites_list = {}; @base_sprites_list = {}; end
  end
  $game_temp = FakeTemp.new
  module Settings
    CUSTOM_SPRITES_FILE_PATH = ""
    BASE_SPRITES_FILE_PATH = ""
  end
  require File.expand_path("../003_Game processing/001_StartGame.rb", File.dirname(__FILE__))

  def assert(cond, msg)
    raise "FAIL: #{msg}" unless cond
  end

  src = File.read(File.expand_path("../003_Game processing/001_StartGame.rb", File.dirname(__FILE__)))
  assert(!src.lines.any? { |l| l =~ /^\s*pbLoadBattleAnimations\b/ }, "Game.initialize no longer eagerly calls pbLoadBattleAnimations")
  assert(!src.include?("File.exists?"), "001_StartGame.rb uses File.exist? instead of File.exists?")

  Dir.mktmpdir do |dir|
    custom_txt = File.join(dir, "CUSTOM_SPRITES")
    base_txt   = File.join(dir, "BASE_SPRITES")
    File.open(custom_txt, "w") { |f| f.puts "1.2.png\n1.2a.png\n25.25b.png" }
    File.open(base_txt, "w") { |f| f.puts "1.png\n1a.png\n25.png" }
    Settings.send(:remove_const, :CUSTOM_SPRITES_FILE_PATH)
    Settings.const_set(:CUSTOM_SPRITES_FILE_PATH, custom_txt)
    Settings.send(:remove_const, :BASE_SPRITES_FILE_PATH)
    Settings.const_set(:BASE_SPRITES_FILE_PATH, base_txt)

    Game.load_sprites_list_caches
    assert(File.exist?(custom_txt + ".rxdata"), "custom .rxdata cache generated")
    assert(File.exist?(base_txt + ".rxdata"), "base .rxdata cache generated")
    assert($game_temp.custom_sprites_list.keys.include?("1.2") || !$game_temp.custom_sprites_list.empty?, "custom index populated")
    assert(!$game_temp.base_sprites_list.empty?, "base index populated")

    # Reload purely from .rxdata with txt removed
    File.delete(custom_txt)
    File.delete(base_txt)
    $game_temp = FakeTemp.new
    Game.load_sprites_list_caches
    assert(!$game_temp.custom_sprites_list.empty?, "loaded custom cache without txt")
    assert(!$game_temp.base_sprites_list.empty?, "loaded base cache without txt")
  end

  puts "PASS: test_sprite_list_cache (8 assertions)"
end
