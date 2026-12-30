# Unit tests for explicit .PNG extension lookup in pbResolveBitmap.
# Run with: ruby 052_Tests/test_png_extension_resolution.rb
if __FILE__ == $0
  require "tmpdir"
  class String; def last; self[-1, 1]; end; end
  def pbLocalizedBitmapFilename(p); p; end
  root = File.expand_path("..", File.dirname(__FILE__))
  require File.join(root, "001_Technical/002_Files/001_FileTests.rb")

  module RTP; def self.eachPathFor(p); yield p; end; end
  $probed = []
  def pbTryString(x)
    $probed << x
    File.exist?(x) ? x : nil
  end

  Dir.mktmpdir do |dir|
    Dir.chdir(dir) do
      File.open("icon.PNG", "wb") { |f| f.write("x") }
      $probed.clear
      res = pbResolveBitmap("icon.PNG")
      raise "FAIL: expected icon.PNG, got #{res.inspect}" unless res == "icon.PNG"
      raise "FAIL: should probe .PNG first, got #{$probed.inspect}" unless $probed.first == "icon.PNG"

      $probed.clear
      res2 = pbResolveBitmap("icon")
      raise "FAIL: fallback without ext failed, got #{res2.inspect}" unless res2 && res2.downcase == "icon.png"
      raise "FAIL: extensionless should probe .png first, got #{$probed.inspect}" unless $probed.first == "icon.png"
    end
  end

  puts "PASS: test_png_extension_resolution (3 assertions)"
end
