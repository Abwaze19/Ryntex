class AddEncryptedGithubTokenToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :encrypted_github_token, :text
    add_column :users, :encrypted_github_token_iv, :string
  end
end
