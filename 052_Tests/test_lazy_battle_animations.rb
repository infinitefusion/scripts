# Unit tests for LazyPBAnimations chunked loader (PR #58).
# Run with: ruby 052_Tests/test_lazy_battle_animations.rb
if __FILE__ == $0
  require "tmpdir"
  class PokemonTemp
    attr_accessor :battleAnims
  end
  def pbRgssExists?(_p); false; end
  def load_data(p); File.open(p, "rb") { |f| Marshal.load(f) }; end
  require File.expand_path("../010_Data/002_PBS data/001_MiscPBSData.rb", File.dirname(__FILE__))

  def assert_eq(expected, actual, msg)
    raise "FAIL: #{msg} (expected #{expected.inspect}, got #{actual.inspect})" unless expected == actual
  end

  Dir.mktmpdir do |dir|
    chunks_path = File.join(dir, "PkmnAnimations_chunks.bin")
    offsets = []
    File.open(chunks_path, "wb") do |f|
      ["Tackle", "Common:Shiny", "Surf"].each do |name|
        blob = Marshal.dump(name)
        offsets << [f.pos, blob.length]
        f.write(blob)
      end
    end
    idx = {
      :offsets => offsets,
      :common => { "Common:Shiny" => 1 },
      :length => 3,
      :selected => 0
    }
    lazy = LazyPBAnimations.new(idx, chunks_path)
    assert_eq(3, lazy.length, "length matches index")
    assert_eq("Tackle", lazy[0], "loads animation 0 on demand")
    assert_eq("Surf", lazy[-1], "supports negative index")
    assert_eq("Common:Shiny", lazy.find_common("Common:Shiny"), "find_common O(1) lookup")
    assert_eq(nil, lazy.find_common("Common:Missing"), "missing common returns nil")

    lazy[0] = "Edited"
    assert_eq("Edited", lazy[0], "override via []=")
    assert_eq(["Edited", "Common:Shiny", "Surf"], lazy.array, "array materializes all entries")
    collected = []
    lazy.each { |a| collected << a }
    assert_eq(3, collected.length, "each iterates all entries")
    lazy.close
  end

  puts "PASS: test_lazy_battle_animations (8 assertions)"
end
