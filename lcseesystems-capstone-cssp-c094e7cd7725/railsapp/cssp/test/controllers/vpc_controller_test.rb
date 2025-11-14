require "test_helper"

class VpcControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get vpc_index_url
    assert_response :success
  end
end
