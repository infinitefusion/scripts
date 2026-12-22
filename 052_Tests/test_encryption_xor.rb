# Unit tests for Encryption.xor (PR #46). Run with: ruby 052_Tests/test_encryption_xor.rb
if __FILE__ == $0
  require File.expand_path("../001_Technical/000_Encryption.rb", File.dirname(__FILE__))

  def assert_eq(expected, actual, msg)
    raise "FAIL: #{msg} (expected #{expected.inspect}, got #{actual.inspect})" unless expected == actual
  end

  def ref_xor(data)
    key = Encryption::ENCRYPTION_KEY
    bytes = []
    data.length.times { |i| bytes << (data[i].ord ^ key[i % key.length]) }
    bytes.pack("C*")
  end

  [
    "",
    "a",
    "hello",
    "0123456789abcdef",
    "0123456789abcdefX",
    "A" * 100,
    ((0..255).to_a.pack("C*") * 1025) + "tail!" # crosses 256 KiB chunk boundary
  ].each do |sample|
    enc = Encryption.xor(sample)
    assert_eq(ref_xor(sample), enc, "matches ref xor for len=#{sample.length}")
    dec = Encryption.xor(enc)
    exp = sample.dup
    exp.force_encoding("ASCII-8BIT") if exp.respond_to?(:force_encoding)
    assert_eq(exp, dec, "round-trip for len=#{sample.length}")
  end

  puts "PASS: test_encryption_xor (14 assertions)"
end
