# Unit tests for custom Pokedex entry LRU cache & optional index (PR #57).
# Run with: ruby 052_Tests/test_custom_dex_index.rb
if __FILE__ == $0
  require "tmpdir"
  require "json"
  module Settings
    CUSTOM_DEX_ENTRIES_PATH = ""
  end
  module HTTPLite
    module JSON
      def self.parse(s); ::JSON.parse(s); end
    end
  end
  def echoln(*); end
  class PokemonPokedexInfo_Scene; end
  require File.expand_path("../016_UI/Pokedex/004_UI_Pokedex_Entry.rb", File.dirname(__FILE__))

  def assert_eq(expected, actual, msg)
    raise "FAIL: #{msg} (expected #{expected.inspect}, got #{actual.inspect})" unless expected == actual
  end

  FakeSprite = Struct.new(:fn) { def to_filename; fn; end }
  scene = PokemonPokedexInfo_Scene.new

  Dir.mktmpdir do |dir|
    dex_path = File.join(dir, "dex.json")
    idx_path = File.join(dir, "dex_idx.bin")
    e1 = '{"sprite":"1.1.png","entry":"First entry","author":"Alice"}'
    e2 = '{"sprite":"2.2.png","entry":"Second entry","author":"Bob"}'
    raw = "[" + e1 + "," + e2 + "]"
    File.open(dex_path, "wb") { |f| f.write(raw) }
    Settings.send(:remove_const, :CUSTOM_DEX_ENTRIES_PATH)
    Settings.const_set(:CUSTOM_DEX_ENTRIES_PATH, dex_path)

    # Fallback without index
    res = scene.getCustomDexEntry(FakeSprite.new("1.1.png"))
    assert_eq([["First entry", "Alice"]], res, "fallback lookup without dex_idx.bin")
    # Mutation safety on cached entry
    res[0][0] = "MUTATED"
    res2 = scene.getCustomDexEntry(FakeSprite.new("1.1.png"))
    assert_eq("First entry", res2[0][0], "cache immune to caller mutation")

    # Valid binary index lookup
    off1 = 1
    off2 = 1 + e1.length + 1
    File.open(idx_path, "wb") do |f|
      f.write("#DEXIDX #{raw.length}\n")
      f.write("1.1.png\t#{off1}\t#{e1.length}\n")
      f.write("2.2.png\t#{off2}\t#{e2.length}\n")
    end
    # Bump mtime so signature invalidates cache and picks up index
    File.utime(Time.now + 2, Time.now + 2, dex_path)
    res3 = scene.getCustomDexEntry(FakeSprite.new("2.2.png"))
    assert_eq([["Second entry", "Bob"]], res3, "indexed lookup returns matching entry")
    assert_eq(nil, scene.getCustomDexEntry(FakeSprite.new("9.9.png")), "indexed missing key returns nil")
  end

  puts "PASS: test_custom_dex_index (5 assertions)"
end
