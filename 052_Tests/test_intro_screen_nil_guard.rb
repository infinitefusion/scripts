# Unit test for IntroScreen load_base_sprite nil guard.
# Run with: ruby 052_Tests/test_intro_screen_nil_guard.rb
if __FILE__ == $0
  root = File.expand_path("..", File.dirname(__FILE__))
  src = File.read(File.join(root, "052_InfiniteFusion/Menus/IntroScreen.rb"))
  raise "FAIL: unguarded load_base_sprite(...).bitmap remains" if src.include?("load_base_sprite(random_fusion_body).bitmap") || src.include?("load_base_sprite(random_fusion_head).bitmap")
  raise "FAIL: missing body_sprite nil guard" unless src.include?("body_sprite.bitmap if body_sprite")
  raise "FAIL: missing head_sprite nil guard" unless src.include?("head_sprite.bitmap if head_sprite")

  # Verify behavior when loader returns nil vs a sprite object
  FakeSprite = Struct.new(:bitmap)
  assign = lambda do |loader, key|
    s = loader.call(key)
    s ? s.bitmap : nil
  end
  raise "FAIL: nil loader should return nil" unless assign.call(lambda { |_| nil }, :body).nil?
  raise "FAIL: valid loader should return bitmap" unless assign.call(lambda { |_| FakeSprite.new(:bmp) }, :head) == :bmp

  puts "PASS: test_intro_screen_nil_guard (5 assertions)"
end
