#===============================================================================
# Data caches.
#===============================================================================
class PokemonTemp
  attr_accessor :townMapData
  attr_accessor :phoneData
  attr_accessor :speciesShadowMovesets
  attr_accessor :regionalDexes
  attr_accessor :battleAnims
  attr_accessor :moveToAnim
  attr_accessor :mapInfos
end

def pbClearData
  if $PokemonTemp
    $PokemonTemp.townMapData           = nil
    $PokemonTemp.phoneData             = nil
    $PokemonTemp.speciesShadowMovesets = nil
    $PokemonTemp.regionalDexes         = nil
    $PokemonTemp.battleAnims.close if $PokemonTemp.battleAnims.respond_to?(:close)
    $PokemonTemp.battleAnims           = nil
    $PokemonTemp.moveToAnim            = nil
    $PokemonTemp.mapInfos              = nil
  end
  MapFactoryHelper.clear
  $PokemonEncounters.setup($game_map.map_id) if $game_map && $PokemonEncounters
  if pbRgssExists?("Data/Tilesets.rxdata")
    $data_tilesets = load_data("Data/Tilesets.rxdata")
  end
end

#===============================================================================
# Method to get Town Map data.
#===============================================================================
def pbLoadTownMapData
  $PokemonTemp = PokemonTemp.new if !$PokemonTemp
  if !$PokemonTemp.townMapData
    $PokemonTemp.townMapData = load_data("Data/town_map.dat")
  end
  return $PokemonTemp.townMapData
end

#===============================================================================
# Method to get phone call data.
#===============================================================================
def pbLoadPhoneData
  $PokemonTemp = PokemonTemp.new if !$PokemonTemp
  if !$PokemonTemp.phoneData
    if pbRgssExists?("Data/phone.dat")
      $PokemonTemp.phoneData = load_data("Data/phone.dat")
    end
  end
  return $PokemonTemp.phoneData
end

#===============================================================================
# Method to get Shadow Pokémon moveset data.
#===============================================================================
def pbLoadShadowMovesets
  $PokemonTemp = PokemonTemp.new if !$PokemonTemp
  if !$PokemonTemp.speciesShadowMovesets
    $PokemonTemp.speciesShadowMovesets = load_data("Data/shadow_movesets.dat") || []
  end
  return $PokemonTemp.speciesShadowMovesets
end

#===============================================================================
# Method to get Regional Dexes data.
#===============================================================================
def pbLoadRegionalDexes
  $PokemonTemp = PokemonTemp.new if !$PokemonTemp
  if !$PokemonTemp.regionalDexes
    $PokemonTemp.regionalDexes = load_data("Data/regional_dexes.dat")
  end
  return $PokemonTemp.regionalDexes
end

#===============================================================================
# Lazy on-demand battle animations loader (avoids 12 MB Marshal.load freeze).
#===============================================================================
class LazyPBAnimations
  include Enumerable
  attr_accessor :selected

  CACHE_MAX = 64

  def initialize(index_data, chunks_path)
    @chunks_path = chunks_path
    @offsets     = index_data[:offsets] || []
    @common      = index_data[:common] || {}
    @length      = index_data[:length] || @offsets.length
    @selected    = index_data[:selected] || 0
    @cache       = {}
    @overrides   = {}
    @file        = nil
  end

  def length
    return @length
  end
  alias size length

  def [](i)
    return nil if i.nil?
    i += @length if i < 0
    return nil if i < 0 || i >= @length
    return @overrides[i] if @overrides.key?(i)
    if @cache.key?(i)
      val = @cache.delete(i)
      @cache[i] = val
      return val
    end
    span = @offsets[i]
    return nil unless span
    anim = load_chunk(span[0], span[1])
    @cache.shift if @cache.size >= CACHE_MAX
    @cache[i] = anim
    return anim
  end

  def []=(i, value)
    @overrides[i] = value
    @cache.delete(i)
    @length = i + 1 if i >= @length
  end

  def find_common(full_name)
    idx = @common[full_name]
    return nil unless idx
    return self[idx]
  end

  def each
    if !block_given?
      return enum_for(:each) if respond_to?(:enum_for)
      return nil
    end
    i = 0
    while i < @length
      yield self[i]
      i += 1
    end
  end

  def array
    return Array.new(@length) { |i| self[i] }
  end

  def close
    if @file && !@file.closed?
      @file.close
    end
    @file = nil
  end

  private

  def load_chunk(offset, len)
    @file = File.open(@chunks_path, "rb") if !@file || @file.closed?
    @file.seek(offset)
    return Marshal.load(@file.read(len))
  end
end

#===============================================================================
# Methods relating to battle animations data.
#===============================================================================
def pbLoadBattleAnimations
  $PokemonTemp = PokemonTemp.new if !$PokemonTemp
  if !$PokemonTemp.battleAnims
    idx_path    = "Data/PkmnAnimations_index.rxdata"
    chunks_path = "Data/PkmnAnimations_chunks.bin"
    raw_path    = "Data/PkmnAnimations.rxdata"
    if File.exist?(idx_path) && File.exist?(chunks_path)
      index_data = File.open(idx_path, "rb") { |f| Marshal.load(f) }
      if index_data.is_a?(Hash) && (!File.exist?(raw_path) || index_data[:src_size] == File.size(raw_path))
        $PokemonTemp.battleAnims = LazyPBAnimations.new(index_data, chunks_path)
      end
    end
    if !$PokemonTemp.battleAnims && pbRgssExists?(raw_path)
      $PokemonTemp.battleAnims = load_data(raw_path)
    end
  end
  return $PokemonTemp.battleAnims
end

def pbLoadMoveToAnim
  $PokemonTemp = PokemonTemp.new if !$PokemonTemp
  if !$PokemonTemp.moveToAnim
    $PokemonTemp.moveToAnim = load_data("Data/move2anim.dat") || []
  end
  return $PokemonTemp.moveToAnim
end

#===============================================================================
# Method relating to map infos data.
#===============================================================================
def pbLoadMapInfos
  $PokemonTemp = PokemonTemp.new if !$PokemonTemp
  if !$PokemonTemp.mapInfos
    $PokemonTemp.mapInfos = load_data("Data/MapInfos.rxdata")
  end
  return $PokemonTemp.mapInfos
end
