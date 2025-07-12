# frozen_string_literal: true

module Authentication
  extend ActiveSupport::Concern

  included do
    attr_reader :access_token

    before_save :renew_refresh_token_on_password_change
    around_save :drop_all_access_tokens_and_grab_new_on_refresh_token_change
    after_destroy ->(user) { user.clear_all_access_tokens }
  end

  def generate_access_token
    @access_token = write_in_cache(id)
    if @access_token
      access_tokens = read_from_cache(access_tokens_register) || []
      access_tokens << @access_token
      write_in_cache(access_tokens, access_tokens_register)
    end
    @access_token
  end

  def clear_all_access_tokens
    (read_from_cache(access_tokens_register) || []).each do |access_token|
      Rails.cache.delete(access_token)
    end
    write_in_cache([], access_tokens_register, 2.months.from_now)
    @access_token = nil
  end

  def access_tokens_register
    "access_tokens_for_user_#{id}"
  end

  private

  def renew_refresh_token_on_password_change
    self.refresh_token = JwtProcessor.encode(id: id) if password_digest_changed?
  end

  def drop_all_access_tokens_and_grab_new_on_refresh_token_change
    should_change_tokens = refresh_token_changed?
    yield
    return unless should_change_tokens

    clear_all_access_tokens
    generate_access_token
  end

  def write_in_cache(uid, key=SecureRandom.hex(32), expires_in=2.days.from_now)
    Rails.cache.write(key, uid, expires_in: expires_in) ? MessageEncryptor.encrypt(key) : nil
  end

  def read_from_cache(key)
    Rails.cache.read(key)
  end
end
