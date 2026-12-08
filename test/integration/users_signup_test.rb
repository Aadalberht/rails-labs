require "test_helper"

class UsersSignupTest < ActionDispatch::IntegrationTest
  test "invalid signup" do
    get signup_path
    assert_response :success
    assert_no_difference("User.count") do
      post users_path, params: { user: { name: "", email: "invalid",
                                        password: "abc", password_confirmation: "xyz" } }
    end
    assert_response :unprocessable_content
    assert_select "#error_explanation li", minimum: 1
    assert_select "form[action=?]", users_path
  end

  test "valid signup" do
    get signup_path
    assert_difference("User.count", 1) do
      post users_path, params: { user: { name: "New User", email: "New@example.com",
                                        password: "foobar", password_confirmation: "foobar" } }
    end
    user = User.find_by!(email: "new@example.com")
    assert_redirected_to user_path(user)
    follow_redirect!
    assert_response :success
    assert_select ".alert-success", "Welcome to the Sample App!"
    assert_select "h1", text: "New User"
    assert_select ".account-menu a[href=?]", user_path(user)
    assert_select "a[href=?]", login_path, count: 0
  end
end
