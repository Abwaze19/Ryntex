class AddPrivacySettingsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :ai_data_sharing, :boolean
  end
end
