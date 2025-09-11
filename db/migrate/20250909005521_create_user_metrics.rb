class CreateUserMetrics < ActiveRecord::Migration[8.0]
  def change
    create_table :user_metrics do |t|
      t.references :user, null: false, foreign_key: true
      t.string :metric_type
      t.json :metadata

      t.timestamps
    end
  end
end
