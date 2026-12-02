require 'test_helper'

class WelcomeControllerTest < ActionController::TestCase
  test "should get index" do
    get :index
    assert_response :success
  end

  test "does not show friend invites when none are incoming" do
    get :index
    assert_response :success
    assert_select "#friendcount", 0
  end

end
