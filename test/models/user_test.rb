require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = User.new(name: "Example User", email: "user@example.com",
                     password: "foobar", password_confirmation: "foobar")
  end

  test "should be valid" do
    assert @user.valid?
  end

  test "name should be present" do
    @user.name = " "
    assert_not @user.valid?
  end

  test "email should be present" do
    @user.email = " "
    assert_not @user.valid?
  end

  test "name should not be too long" do
    @user.name = "a" * 51
    assert_not @user.valid?
  end

  test "email should not be too long" do
    @user.email = "a" * 244 + "@example.com"
    assert_not @user.valid?
  end

  test "email validation should accept valid addresses" do
    %w[user@example.com USER@foo.COM A_US-ER@foo.bar.org
       first.last@foo.jp alice+bob@baz.cn].each do |email|
      @user.email = email
      assert @user.valid?, email
    end
  end

  test "email validation should reject invalid addresses" do
    %w[user@example,com user_at_foo.org user.name@example.
       foo@bar_baz.com foo@bar+baz.com foo@bar..com].each do |email|
      @user.email = email
      assert_not @user.valid?, email
    end
  end

  test "email should be unique regardless of case" do
    duplicate = @user.dup
    duplicate.email = @user.email.upcase
    @user.save!
    assert_not duplicate.valid?
  end

  test "email should be saved as lowercase" do
    @user.email = "Foo@ExAMPle.CoM"
    @user.save!
    assert_equal "foo@example.com", @user.reload.email
  end

  test "password should be present" do
    @user.password = @user.password_confirmation = " " * 6
    assert_not @user.valid?
  end

  test "password should have a minimum length" do
    @user.password = @user.password_confirmation = "a" * 5
    assert_not @user.valid?
  end

  test "password confirmation should match" do
    @user.password_confirmation = "different"
    assert_not @user.valid?
  end

  test "should authenticate with the correct password" do
    @user.save!
    assert_equal @user, @user.authenticate("foobar")
    assert_equal false, @user.authenticate("wrong")
    assert_not_equal "foobar", @user.password_digest
  end

  test "database should enforce unique email" do
    @user.save!
    assert_raises ActiveRecord::RecordNotUnique do
      User.insert_all!([{ name: "Duplicate", email: @user.email,
                         password_digest: @user.password_digest }])
    end
  end
end
