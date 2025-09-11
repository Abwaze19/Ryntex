class AddPriorityAndTimeEstimationToCards < ActiveRecord::Migration[8.0]
  def change
    add_column :cards, :priority, :integer
    add_column :cards, :estimated_hours, :decimal
  end
end
