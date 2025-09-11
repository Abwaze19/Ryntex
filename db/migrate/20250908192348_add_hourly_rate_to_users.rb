class AddHourlyRateToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :hourly_rate, :decimal, precision: 8, scale: 2, default: 50.0, null: false
  end
end
