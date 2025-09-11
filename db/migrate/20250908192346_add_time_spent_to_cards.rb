class AddTimeSpentToCards < ActiveRecord::Migration[8.0]
  def change
    add_column :cards, :time_spent, :integer
  end
end
