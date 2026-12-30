# Unit tests for clearOverworldPokemon early return.
# Run with: ruby 052_Tests/test_clear_overworld_pokemon.rb
if __FILE__ == $0
  $echos = 0
  $cleared = 0
  def echoln(*); $echos += 1; end
  class DynamicOverworldPokemonEvent
    attr_reader :despawned
    def despawn; @despawned = true; end
  end
  class FakeMap
    attr_accessor :events
    def initialize(ev = {}); @events = ev; end
  end
  class FakeSys
    attr_accessor :overworld_encounters
  end
  class FakeTemp
    attr_accessor :overworld_pokemon_on_map, :tempEvents,
                  :overworld_wild_battle_triggered, :overworld_wild_battle_participants
    def pbClearTempEvents; $cleared += 1; end
  end

  # Load only clearOverworldPokemon definition from the file
  src = File.read(File.expand_path("../053_PIF_Hoenn/OverworldPokemon/OverworldPokemonSpawning.rb", File.dirname(__FILE__)))
  fn = src[/^def clearOverworldPokemon\b.*?^end/m]
  raise "FAIL: could not extract clearOverworldPokemon" unless fn
  eval(fn)

  # 1. Early return when overworld encounters disabled and nothing active
  $game_map = FakeMap.new({ 1 => DynamicOverworldPokemonEvent.new })
  $PokemonSystem = FakeSys.new; $PokemonSystem.overworld_encounters = false
  $PokemonTemp = FakeTemp.new
  $PokemonTemp.overworld_pokemon_on_map = []
  $PokemonTemp.tempEvents = {}
  $echos = 0; $cleared = 0
  clearOverworldPokemon
  raise "FAIL: should skip cloning/clearing when disabled and empty" unless $echos == 0 && $cleared == 0
  raise "FAIL: should still reset battle flags" unless $PokemonTemp.overworld_wild_battle_triggered == false && $PokemonTemp.overworld_wild_battle_participants == []

  # 2. Runs cleanup when active overworld pokemon exist even if setting is off
  ev = DynamicOverworldPokemonEvent.new
  $game_map = FakeMap.new({ 1 => ev })
  $PokemonTemp.overworld_pokemon_on_map = [1]
  clearOverworldPokemon
  raise "FAIL: should despawn active overworld pokemon" unless ev.despawned && $cleared == 1
  raise "FAIL: should empty overworld_pokemon_on_map" unless $PokemonTemp.overworld_pokemon_on_map == []

  puts "PASS: test_clear_overworld_pokemon (4 assertions)"
end
