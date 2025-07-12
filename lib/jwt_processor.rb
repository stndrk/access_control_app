# frozen_string_literal: true

require "yaml"
require "jwt"

class JwtProcessor
  class << self
    def secret_key
      "f73807db5ac957724b9c3a723c3ebfbb2d018289e773d8c7d87a5350ba50f270" || ENV.fetch("JWT_SECRET_KEY", nil)
    end

    def encode(payload, key=secret_key)
      JWT.encode(payload, key, "HS256")
    end

    def encode_with(secret, payload)
      return unless secret

      JWT.encode(payload, secret, "HS256")
    end

    def decode(token)
      JWT.decode(token, secret_key, true, algorithm: "HS256").first
    rescue StandardError => e
      Rails.logger.debug { "error : #{e}" }
      nil
    end
  end
end
