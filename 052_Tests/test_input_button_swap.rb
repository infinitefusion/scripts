# Unit tests for in-game Confirm/Cancel & Cancel/Run swap (PR #55).
# Run with: ruby 052_Tests/test_input_button_swap.rb
if __FILE__ == $0
  module Input
    C = :C; B = :B; A = :A; X = :X; Y = :Y; Z = :Z; L = :L; R = :R
    def self.press?(k); k; end
    def self.trigger?(k); k; end
    def self.repeat?(k); k; end
  end
  FakeSys = Struct.new(:swap_confirm_cancel, :swap_back_action)
  $PokemonSystem = FakeSys.new(0, 0)
  require File.expand_path("../001_Technical/004_Input.rb", File.dirname(__FILE__))

  def assert_eq(expected, actual, msg)
    raise "FAIL: #{msg} (expected #{expected.inspect}, got #{actual.inspect})" unless expected == actual
  end

  # Default (0, 0)
  assert_eq(Input::USE, Input.press?(Input::USE), "default USE")
  assert_eq(Input::BACK, Input.trigger?(Input::BACK), "default BACK")
  assert_eq(Input::ACTION, Input.repeat?(Input::ACTION), "default ACTION")

  # Swap Confirm/Cancel (1, 0)
  $PokemonSystem.swap_confirm_cancel = 1
  assert_eq(Input::BACK, Input.press?(Input::USE), "swap C/B: USE -> BACK")
  assert_eq(Input::USE, Input.trigger?(Input::BACK), "swap C/B: BACK -> USE")
  assert_eq(Input::ACTION, Input.repeat?(Input::ACTION), "swap C/B: ACTION unchanged")

  # Swap Cancel/Run (0, 1)
  $PokemonSystem.swap_confirm_cancel = 0
  $PokemonSystem.swap_back_action = 1
  assert_eq(Input::USE, Input.press?(Input::USE), "swap B/A: USE unchanged")
  assert_eq(Input::ACTION, Input.trigger?(Input::BACK), "swap B/A: BACK -> ACTION")
  assert_eq(Input::BACK, Input.repeat?(Input::ACTION), "swap B/A: ACTION -> BACK")

  # Both swaps enabled (1, 1)
  $PokemonSystem.swap_confirm_cancel = 1
  assert_eq(Input::ACTION, Input.press?(Input::BACK), "both: BACK -> ACTION")
  assert_eq(Input::BACK, Input.press?(Input::USE), "both: USE -> BACK")
  assert_eq(Input::USE, Input.press?(Input::ACTION), "both: ACTION -> USE")

  # Nil system safety
  $PokemonSystem = nil
  assert_eq(Input::USE, Input.press?(Input::USE), "nil system returns original button")

  puts "PASS: test_input_button_swap (13 assertions)"
end
