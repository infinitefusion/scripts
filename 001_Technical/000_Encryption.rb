module Encryption
  ENCRYPTION_KEY = [0x4A, 0x8F, 0x2C, 0xE1, 0x73, 0xB5, 0x96, 0x0D,
                    0x5E, 0xA2, 0x3F, 0xC7, 0x81, 0x14, 0x6B, 0xD9]
  KEY_U32 = ENCRYPTION_KEY.pack("C*").unpack("V4").freeze
  CHUNK_BYTES = 262_144 # 256 KiB (multiple of 16)

  def self.xor(data)
    data = data.dup.force_encoding("ASCII-8BIT") if data.respond_to?(:force_encoding)
    len = data.length
    return [].pack("C*") if len == 0

    out = [].pack("C*")
    k0, k1, k2, k3 = KEY_U32
    offset = 0

    while offset + 16 <= len
      n = len - offset
      n = CHUNK_BYTES if n > CHUNK_BYTES
      n = (n / 16) * 16
      words = data[offset, n].unpack("V*")
      i = 0
      wlen = words.length
      while i < wlen
        words[i]     ^= k0
        words[i + 1] ^= k1
        words[i + 2] ^= k2
        words[i + 3] ^= k3
        i += 4
      end
      out << words.pack("V*")
      offset += n
    end

    if offset < len
      rem = data[offset, len - offset].unpack("C*")
      j = 0
      rlen = rem.length
      while j < rlen
        rem[j] ^= ENCRYPTION_KEY[j]
        j += 1
      end
      out << rem.pack("C*")
    end

    out
  end
end
