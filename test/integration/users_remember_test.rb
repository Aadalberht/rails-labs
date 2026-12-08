require "test_helper"

class UsersRememberTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(name: "Example User", email: "remember@example.com",
                         password: "foobar", password_confirmation: "foobar")
  end

  test "remembered login restores a session and logout forgets the user" do
    login_with("1")
    token = cookies[:remember_token]
    assert token.present?
    assert @user.reload.authenticated?(token)
    assert_not_equal token, @user.remember_digest

    encrypted_id = cookies[:user_id]
    reset!
    cookies[:user_id] = encrypted_id
    cookies[:remember_token] = token
    get root_path
    assert_select ".account-menu a[href=?]", user_path(@user)

    delete logout_path
    assert_redirected_to root_path
    assert_nil @user.reload.remember_digest
    assert cookies[:remember_token].blank?
    assert cookies[:user_id].blank?
    assert_not @user.authenticated?(token)
  end

  test "login without remembering clears the persistent cookies" do
    login_with("1")
    login_with("0")
    assert cookies[:remember_token].blank?
    assert cookies[:user_id].blank?
    follow_redirect!
    assert_select ".account-menu a[href=?]", user_path(@user)
  end

  test "a revoked session no longer shows the account menu" do
    login_with("0")
    @user.reload.forget
    get root_path
    assert_select "a[href=?]", login_path
    assert_select ".account-menu", count: 0
  end

  private

  def login_with(remember_me)
    post login_path, params: { session: { email: @user.email, password: "foobar",
                                        remember_me: remember_me } }
    assert_redirected_to user_path(@user)
  end
end
