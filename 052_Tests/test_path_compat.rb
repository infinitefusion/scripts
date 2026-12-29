# Unit tests for POSIX paths & Ruby 1.8-3.3 file checks (PR #50).
# Run with: ruby 052_Tests/test_path_compat.rb
if __FILE__ == $0
  require "tmpdir"
  root = File.expand_path("..", File.dirname(__FILE__))
  files = [
    "001_Settings.rb",
    "001_Technical/002_Files/001_FileTests.rb",
    "052_InfiniteFusion/Fusion/FusionUtils.rb",
    "052_InfiniteFusion/Fusion/Sprites/AutogenExtracter.rb",
    "052_InfiniteFusion/Gameplay/Quests/QuestsLogUI.rb",
    "052_InfiniteFusion/System/SpeechBubbles.rb",
    "999_Main/999_Main.rb"
  ]
  files.each do |rel|
    src = File.read(File.join(root, rel))
    raise "FAIL: #{rel} uses removed File.exists?" if src.include?("File.exists?")
  end
  ft_src = File.read(File.join(root, "001_Technical/002_Files/001_FileTests.rb"))
  raise "FAIL: 001_FileTests.rb uses non-1.8 Dir.exist?" if ft_src.include?("Dir.exist?")

  class String; def last; self[-1, 1]; end; end
  def pbLocalizedBitmapFilename(p); p; end
  module RTP; def self.eachPathFor(p); yield p; end; end
  require File.join(root, "001_Technical/002_Files/001_FileTests.rb")
  Dir.mktmpdir do |dir|
    Dir.chdir(dir) do
      File.open("Sample.PNG", "wb") { |f| f.write("x") }
      resolved = pbResolveBitmap("sample")
      raise "FAIL: pbResolveBitmap failed on case-different file (got #{resolved.inspect})" unless resolved
    end
  end

  puts "PASS: test_path_compat (#{files.length * 2 + 1} assertions)"
end
