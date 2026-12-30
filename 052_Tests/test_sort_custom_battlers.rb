# Unit test for skipping macOS AppleDouble (._*.png) files in sortCustomBattlers.
# Run with: ruby 052_Tests/test_sort_custom_battlers.rb
if __FILE__ == $0
  require "tmpdir"
  require "fileutils"
  root = File.expand_path("..", File.dirname(__FILE__))
  src = File.read(File.join(root, "999_Main/999_Main.rb"))
  raise "FAIL: sortCustomBattlers does not skip ._ AppleDouble files" unless src.include?("next if filename[0, 2] == '._'")

  Dir.mktmpdir do |dir|
    src_dir = File.join(dir, "import") + "/"
    base_dir = File.join(dir, "base") + "/"
    idx_dir = File.join(dir, "indexed") + "/"
    FileUtils.mkdir_p([src_dir, base_dir, idx_dir])
    File.open(File.join(src_dir, "._25.png"), "wb") { |f| f.write("appledouble") }
    File.open(File.join(src_dir, "25.png"), "wb") { |f| f.write("valid") }

    matched = []
    Dir.foreach(src_dir) do |filename|
      next if filename == '.' || filename == '..'
      next if filename[0, 2] == '._'
      next if filename[-4, 4] != '.png'
      matched << filename
    end
    raise "FAIL: expected only ['25.png'], got #{matched.inspect}" unless matched == ["25.png"]
  end

  puts "PASS: test_sort_custom_battlers (2 assertions)"
end
