# Unit tests for sparse message tables & fallback reuse (PR #47).
# Run with: ruby 052_Tests/test_sparse_messages.rb
if __FILE__ == $0
  require "tmpdir"
  def echoln(*); end
  def _INTL(s, *args); s; end
  def nil_or_empty?(s); s.nil? || s.empty?; end
  module Encryption
    @calls = 0
    def self.calls; @calls; end
    def self.reset; @calls = 0; end
    def self.xor(data); @calls += 1; data.unpack("C*").map { |b| b ^ 0x4A }.pack("C*"); end
  end
  require File.expand_path("../001_Technical/003_Intl_Messages.rb", File.dirname(__FILE__))

  def assert_eq(expected, actual, msg)
    raise "FAIL: #{msg} (expected #{expected.inspect}, got #{actual.inspect})" unless expected == actual
  end

  msgs = Messages.new
  arr = Array.new(Messages::SPARSE_ARRAY_THRESHOLD + 5, "")
  arr[1] = "Bulbasaur"
  arr[Messages::SPARSE_ARRAY_THRESHOLD + 2] = "Triple"
  msgs.setMessages(1, arr)
  assert_eq(Hash, msgs.messages[1].class, "sparse array stored as Hash")
  assert_eq("Bulbasaur", msgs.get(1, 1), "get existing sparse entry")
  assert_eq("", msgs.get(1, 50), "get missing sparse entry returns empty")
  assert_eq(Messages::SPARSE_ARRAY_THRESHOLD + 3, msgs.getCount(1), "getCount on sparse Hash")

  Dir.mktmpdir do |dir|
    plain = File.join(dir, "plain.dat")
    enc   = File.join(dir, "enc.dat")
    data  = [[], { 1 => "One" }, ["", "Hello"]]
    File.open(plain, "wb") { |f| f.write(Marshal.dump(data)) }
    Encryption.reset
    m = Messages.new
    m.loadMessageFile(plain)
    assert_eq(0, Encryption.calls, "plain Marshal skips Encryption.xor")
    assert_eq("Hello", m.get(2, 1), "plain Marshal loaded")

    File.open(enc, "wb") { |f| f.write(Encryption.xor(Marshal.dump(data))) }
    Encryption.reset
    m2 = Messages.new
    m2.loadMessageFile(enc)
    assert_eq(1, Encryption.calls, "encrypted file uses Encryption.xor")
    assert_eq("Hello", m2.get(2, 1), "encrypted file loaded")
  end

  fb = Messages.new("Data/messages.dat", true)
  fb.setLoadedMessages([[], ["", "FallbackOK"]])
  assert_eq("FallbackOK", fb.get(1, 1), "setLoadedMessages shares data without disk reload")

  puts "PASS: test_sparse_messages (9 assertions)"
end
