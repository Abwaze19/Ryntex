class AddEncryptedFieldsToCards < ActiveRecord::Migration[8.0]
  def change
    add_column :cards, :encrypted_description, :text
    add_column :cards, :encrypted_description_iv, :string
    add_column :cards, :encrypted_ai_suggestions, :text
    add_column :cards, :encrypted_ai_suggestions_iv, :string
  end
end
