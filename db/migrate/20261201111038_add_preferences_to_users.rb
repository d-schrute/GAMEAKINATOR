class AddPreferencesToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :liked_game, :string
    add_column :users, :disliked_game, :string
  end
end
