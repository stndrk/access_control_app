# frozen_string_literal: true

module Request
  extend ActiveSupport::Concern

  included do
    before_action :decrypt_request, if: -> { params[:body].present? }
    after_action :encrypt_response, if: -> { response.body.present? }
  end

  attr_reader :decrypt_params, :encrypt_params

  def decrypt_request
    @decrypt_params ||= Aes256CbcEncryption.decrypt_data(params[:body]).with_indifferent_access
    params.merge!(@decrypt_params).except(:body)
  rescue StandardError => e
    render json: {success: false, errors: "Failed to decode request: #{e.message}"}, status: :unauthorized
  end

  def encrypt_response
    data = begin
      JSON.parse(response.body)
    rescue JSON::ParserError
      response.body
    end
    encrypted_body = Aes256CbcEncryption.encrypt_data(data)
    response.body = encrypted_body
    # rescue StandardError => e
    #   render json: {success: false, errors: "Failed to encrypt response: #{e.message}"}, status: :internal_server_error
  end
end
