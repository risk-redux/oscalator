require "test_helper"

class OscalDocumentsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get oscal_documents_index_url
    assert_response :success
  end
end
