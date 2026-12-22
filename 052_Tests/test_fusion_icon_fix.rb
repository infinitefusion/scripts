# Unit tests for fusion icon blt, disposal, and shiny suffix fix (PR #52).
# Run with: ruby 052_Tests/test_fusion_icon_fix.rb
if __FILE__ == $0
  root = File.expand_path("..", File.dirname(__FILE__))
  icons_src = File.read(File.join(root, "052_InfiniteFusion/ImprovedShinies/Shinies_PokemonIcons.rb"))
  storage_src = File.read(File.join(root, "052_InfiniteFusion/ImprovedShinies/Shinies_PokemonStorage.rb"))
  pokeradar_src = File.read(File.join(root, "013_Items/004_1_PokeradarUI.rb"))
  sprites_src = File.read(File.join(root, "014_Pokemon/001_Pokemon-related/003_Pokemon_Sprites.rb"))

  raise "FAIL: body/head shiny suffixes still swapped" unless icons_src.include?('shinySuffix += "_bodyShiny" if @pokemon.bodyShiny?')
  raise "FAIL: headShiny suffix wrong" unless icons_src.include?('shinySuffix += "_headShiny" if @pokemon.headShiny?')
  [icons_src, storage_src, pokeradar_src, sprites_src].each_with_index do |src, i|
    raise "FAIL: file #{i} still uses slow set_pixel loop" if src.include?("set_pixel")
    raise "FAIL: file #{i} missing blt optimization" unless src.include?(".blt(")
    raise "FAIL: file #{i} missing dispose cleanup" unless src.include?(".dispose")
  end
  raise "FAIL: storage missing dispose of temp bitmaps" unless storage_src.include?("headSprite.dispose") && storage_src.include?("bodySprite.dispose")

  puts "PASS: test_fusion_icon_fix (15 assertions)"
end
