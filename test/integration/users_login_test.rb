require "test_helper"

class UsersLoginTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(name: "Example User", email: "example@example.com",
                         password: "foobar", password_confirmation: "foobar")
  end

  test "invalid login shows a temporary error" do
    get login_path
    assert_response :success
    post login_path, params: { session: { email: @user.email, password: "wrong" } }
    assert_response :unprocessable_content
    assert_select ".alert-danger", "Invalid email/password combination"
    get root_path
    assert_select ".alert-danger", count: 0
    assert_select "a[href=?]", login_path
  end

  test "valid login and logout change the navigation" do
    post login_path, params: { session: { email: @user.email.upcase, password: "foobar" } }
    assert_redirected_to user_path(@user)
    follow_redirect!
    assert_select "a[href=?]", login_path, count: 0
    assert_select ".account-menu a[href=?]", user_path(@user)
    assert_select "form[action=?] button", logout_path, "Log out"

    delete logout_path
    assert_response :see_other
    assert_redirected_to root_path
    follow_redirect!
    assert_select "a[href=?]", login_path
    assert_select ".account-menu", count: 0
  end
end
