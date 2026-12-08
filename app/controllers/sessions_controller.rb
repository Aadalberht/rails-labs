class SessionsController < ApplicationController
  def new
  end

  def create
    credentials = params.expect(session: %i[email password remember_me])
    user = User.find_by(email: credentials[:email].to_s.strip.downcase)
    if user&.authenticate(credentials[:password].to_s)
      if credentials[:remember_me] == "1"
        remember user
      else
        forget user
      end
      log_in user
      redirect_to user, status: :see_other
    else
      flash.now[:danger] = "Invalid email/password combination"
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    log_out
    redirect_to root_url, status: :see_other
  end
end
