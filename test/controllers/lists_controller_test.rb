require "test_helper"

class ListsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @board = boards(:one)
    @list = lists(:one)
    sign_in @user
  end

  test "should get new" do
    get new_board_list_url(@board)
    assert_response :success
  end

  test "should create list" do
    assert_difference("List.count") do
      post board_lists_url(@board), params: { list: { position: @list.position, title: @list.title } }
    end

    assert_redirected_to board_url(@board)
  end

  test "should show list" do
    get board_list_url(@board, @list)
    assert_response :success
  end

  test "should get edit" do
    get edit_board_list_url(@board, @list)
    assert_response :success
  end

  test "should update list" do
    patch board_list_url(@board, @list), params: { list: { position: @list.position, title: @list.title } }
    assert_redirected_to board_url(@board)
  end

  test "should destroy list" do
    assert_difference("List.count", -1) do
      delete board_list_url(@board, @list)
    end

    assert_redirected_to board_url(@board)
  end
end
