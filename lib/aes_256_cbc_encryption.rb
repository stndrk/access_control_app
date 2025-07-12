# frozen_string_literal: true

require "openssl"
require "base64"
require "json"

class Aes256CbcEncryption
  class << self
    def cipher
      OpenSSL::Cipher.new("AES-256-CBC")
    end

    def decrypt(key, value)
      aes = cipher
      aes.decrypt
      aes.key = key
      aes.update(Base64.decode64(value.to_s)) + aes.final
    end

    def encrypt(key, value)
      c = cipher
      c.encrypt
      c.key = key
      c.iv = cipher.random_iv
      Base64.strict_encode64(c.update(value) + c.final)
    end

    def encrypt_data(data)
      e = cipher
      e.encrypt
      e.key = secret_key
      iv = e.random_iv
      encrypted_data = e.update(data.to_json) + e.final
      Base64.strict_encode64(iv + encrypted_data)
    end

    def decrypt_data(encrypted_data)
      decoded_data = Base64.decode64(encrypted_data)
      iv = decoded_data[0, 16]
      encrypted_text = decoded_data[16..]
      d = cipher
      d.decrypt
      d.key = secret_key
      d.iv = iv
      decrypted_data = d.update(encrypted_text) + d.final
      JSON.parse(decrypted_data)
    end

    def secret_key
      key = "42a9a43f2d1a8d7eee2465100257e0afb33bc8b327c1c936129d4d29f39efbaa" || ENV.fetch("AES_256_KEY", nil)
      @secret_key = [key].pack("H*")
    end
  end
end
