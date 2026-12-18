module Encryption
  ENCRYPTION_KEY = [0x4A, 0x8F, 0x2C, 0xE1, 0x73, 0xB5, 0x96, 0x0D,
                    0x5E, 0xA2, 0x3F, 0xC7, 0x81, 0x14, 0x6B, 0xD9]
  KEY_U32 = ENCRYPTION_KEY.pack("C*").unpack("L<4").freeze
  CHUNK_BYTES = 262_144 # 256 KiB (multiple of 16)

  def self.xor(data)
    len = data.bytesize
    return "".b if len == 0

    out = String.new(capacity: len, encoding: Encoding::BINARY)
    k0, k1, k2, k3 = KEY_U32
    offset = 0

    while offset + 16 <= len
      n = len - offset
      n = CHUNK_BYTES if n > CHUNK_BYTES
      n = (n / 16) * 16
      words = data.byteslice(offset, n).unpack("L<*")
      i = 0
      wlen = words.length
      while i < wlen
        words[i]     ^= k0
        words[i + 1] ^= k1
        words[i + 2] ^= k2
        words[i + 3] ^= k3
        i += 4
      end
      out << words.pack("L<*")
      offset += n
    end

    if offset < len
      rem = data.byteslice(offset, len - offset).bytes
      rem.each_with_index { |b, j| rem[j] = b ^ ENCRYPTION_KEY[j] }
      out << rem.pack("C*")
    end

    out
  end
end