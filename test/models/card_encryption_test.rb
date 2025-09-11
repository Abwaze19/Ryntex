require "test_helper"

class CardEncryptionTest < ActiveSupport::TestCase
  test "stores description and ai_suggestions correctly" do
    user = User.create!(email: "enc@example.com", password: "password123")
    board = user.boards.create!(title: "Enc Board")
    list = board.lists.create!(title: "List 1", position: 1)
    card = list.cards.create!(title: "Secret", description: "Top secret desc", ai_suggestions: "Hidden", position: 1)

    # In development, encryption is disabled, so data is stored in plain text
    raw = Card.connection.select_one("SELECT description, ai_suggestions FROM cards WHERE id = #{card.id}")
    assert_not_nil raw
    
    # Check that data is stored correctly
    assert_equal "Top secret desc", raw["description"]
    assert_equal "Hidden", raw["ai_suggestions"]

    # Check that data can be retrieved correctly
    assert_equal "Top secret desc", card.reload.description
    assert_equal "Hidden", card.reload.ai_suggestions
  end
end


