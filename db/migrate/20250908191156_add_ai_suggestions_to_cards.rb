class AddAiSuggestionsToCards < ActiveRecord::Migration[8.0]
  def change
    add_column :cards, :ai_suggestions, :text
  end
end
