require 'test_helper'

class LocationsControllerTest < ActionController::TestCase
  setup do
    @location = locations(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:locations)
  end

  test "map uses the signed-in user's coordinates" do
    get :map, format: :json

    assert_response :success
    map_options = JSON.parse(response.body)
    assert_equal users(:one).lat.to_f, map_options['lat'].to_f
    assert_equal users(:one).lng.to_f, map_options['lng'].to_f
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create location" do
    assert_difference('Location.count') do
      post :create, location: @location.attributes
    end

    assert_redirected_to location_path(assigns(:location))
  end

  test "should show location" do
    get :show, id: @location.to_param
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @location.to_param
    assert_response :success
  end

  test "should update location" do
    put :update, id: @location.to_param, location: @location.attributes
    assert_redirected_to location_path(assigns(:location))
  end

  test "should destroy location" do
    assert_difference('Location.count', -1) do
      delete :destroy, id: @location.to_param
    end

    assert_redirected_to locations_path
  end
end
