# Unit tests for Sprite_Credits.csv binary search & LRU (PR #51).
# Run with: ruby 052_Tests/test_sprite_credits_bsearch.rb
if __FILE__ == $0
  require "tmpdir"
  module Settings
    CREDITS_FILE_PATH = ""
  end
  root = File.expand_path("..", File.dirname(__FILE__))
  require File.join(root, "052_InfiniteFusion/Fusion/Credits/SpriteCreditsUtils.rb")
  require File.join(root, "052_InfiniteFusion/Fusion/Sprites/FusionSprites.rb")

  def assert_eq(expected, actual, msg)
    raise "FAIL: #{msg} (expected #{expected.inspect}, got #{actual.inspect})" unless expected == actual
  end

  Dir.mktmpdir do |dir|
    csv = File.join(dir, "Sprite_Credits.csv")
    rows = [
      '1.1,alice,main',
      '1.1A,bob,alt',
      '1.1a,carol,alt',
      '1.1b,"dave',
      '",main,',
      '1.2,eve,main',
      '25.25,frank,main'
    ]
    # Pad >200 KB to exercise the binary search path in map_alt_sprite_letters_for_pokemon
    filler = (1000..11000).map { |i| "#{i}.#{i},paduser,main" }
    File.open(csv, "wb") { |f| f.write((rows + filler).join("\n") + "\n") }
    Settings.send(:remove_const, :CREDITS_FILE_PATH)
    Settings.const_set(:CREDITS_FILE_PATH, csv)

    assert_eq("alice", getSpriteCredits("1.1"), "base credit lookup")
    assert_eq("carol", getSpriteCredits("1.1a"), "lowercase alt credit lookup")
    assert_eq("eve", getSpriteCredits("1.2"), "credit after multiline quoted row")
    assert_eq(nil, getSpriteCredits("99999.99999"), "missing credit returns nil")

    alts = map_alt_sprite_letters_for_pokemon("1.1")
    assert_eq("main", alts[""], "base alt suffix")
    assert_eq("alt", alts["A"], "uppercase alt suffix")
    assert_eq("alt", alts["a"], "lowercase alt suffix")

    # Cache invalidation on file update
    sleep 1
    File.open(csv, "wb") { |f| f.write("1.1,updated,main\n") }
    assert_eq("updated", getSpriteCredits("1.1"), "cache invalidated after file update")
  end

  puts "PASS: test_sprite_credits_bsearch (8 assertions)"
end
