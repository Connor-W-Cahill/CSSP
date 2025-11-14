require "test_helper"

class AmiControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get ami_index_url
    assert_response :success
  end
end
