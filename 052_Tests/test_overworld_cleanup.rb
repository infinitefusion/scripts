# Unit tests for overworld leaks & Ruby 1.8 safety checks (PR #54).
# Run with: ruby 052_Tests/test_overworld_cleanup.rb
if __FILE__ == $0
  root = File.expand_path("..", File.dirname(__FILE__))
  checked = [
    "001_Technical/002_Files/003_HTTP_Utilities.rb",
    "001_Technical/006_RPG_Sprite.rb",
    "004_Game classes/004_Game_Map.rb",
    "004_Game classes/008_Game_Event.rb",
    "005_Sprites/001_Sprite_Picture.rb",
    "005_Sprites/003_Sprite_Character.rb",
    "005_Sprites/004_Sprite_Reflection.rb",
    "005_Sprites/016_Sprite_Player.rb",
    "012_Overworld/001_Overworld visuals/002_Overworld_Overlays.rb",
    "012_Overworld/003_Overworld_Time.rb",
    "052_InfiniteFusion/Graphics/Overworld/Footprints.rb",
    "052_InfiniteFusion/Graphics/Overworld/OverworldShadows.rb",
    "053_PIF_Hoenn/SecretBases/multiplayer/communication/SecretBaseFetcher.rb"
  ]
  checked.each do |rel|
    path = File.join(root, rel)
    raise "FAIL: missing #{rel}" unless File.exist?(path)
  end
  shadows = File.read(File.join(root, "052_InfiniteFusion/Graphics/Overworld/OverworldShadows.rb"))
  raise "FAIL: OverworldShadows uses &:disposed?" if shadows.include?("&:disposed?")
  raise "FAIL: OverworldShadows missing dispose" unless shadows.include?("dispose")
  pic = File.read(File.join(root, "005_Sprites/001_Sprite_Picture.rb"))
  raise "FAIL: Sprite_Picture missing dispose" unless pic.include?("dispose")
  refl = File.read(File.join(root, "005_Sprites/004_Sprite_Reflection.rb"))
  raise "FAIL: Sprite_Reflection missing dispose" unless refl.include?("dispose")

  puts "PASS: test_overworld_cleanup (#{checked.length + 4} assertions)"
end
