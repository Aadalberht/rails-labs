module SessionsHelper
  def log_in(user)
    reset_session
    session[:user_id] = user.id
    session[:session_token] = user.session_token
    @current_user = user
  end

  def remember(user)
    user.remember
    options = { httponly: true, same_site: :lax, secure: Rails.env.production? }
    cookies.permanent.encrypted[:user_id] = options.merge(value: user.id)
    cookies.permanent[:remember_token] = options.merge(value: user.remember_token)
  end

  def forget(user)
    user&.forget
    cookies.delete(:user_id)
    cookies.delete(:remember_token)
  end

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = if (id = session[:user_id])
      user = User.find_by(id: id)
      token = session[:session_token]
      digest = user&.remember_digest
      user if token.present? && digest.present? &&
              ActiveSupport::SecurityUtils.secure_compare(token, digest)
    elsif (id = cookies.encrypted[:user_id])
      user = User.find_by(id: id)
      log_in(user) if user&.authenticated?(cookies[:remember_token])
    end
  end

  def logged_in?
    current_user.present?
  end

  def log_out
    forget(current_user)
    reset_session
    @current_user = nil
  end
end
