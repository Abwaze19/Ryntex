class AddNotesToCards < ActiveRecord::Migration[8.0]
  def change
    add_column :cards, :notes, :text
  end
end
