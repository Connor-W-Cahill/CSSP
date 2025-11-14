require "test_helper"

class InstanceMapsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get instance_maps_index_url
    assert_response :success
  end
end
