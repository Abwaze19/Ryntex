require "test_helper"

class CardsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @board = boards(:one)
    @list = lists(:one)
    @card = cards(:one)
    sign_in @user
  end

  test "should get new" do
    get new_board_list_card_url(@board, @list)
    assert_response :success
  end

  test "should create card" do
    assert_difference("Card.count") do
      post board_list_cards_url(@board, @list), params: { card: { description: @card.description, due_date: @card.due_date, position: @card.position, title: @card.title, list_id: @list.id } }
    end

    assert_redirected_to board_url(@board)
  end

  test "should show card" do
    get board_list_card_url(@board, @list, @card)
    assert_response :success
  end

  test "should get edit" do
    get edit_board_list_card_url(@board, @list, @card)
    assert_response :success
  end

  test "should update card" do
    patch board_list_card_url(@board, @list, @card), params: { card: { description: @card.description, due_date: @card.due_date, position: @card.position, title: @card.title } }
    assert_redirected_to board_url(@board)
  end

  test "should destroy card" do
    assert_difference("Card.count", -1) do
      delete board_list_card_url(@board, @list, @card)
    end

    assert_redirected_to board_url(@board)
  end
end
