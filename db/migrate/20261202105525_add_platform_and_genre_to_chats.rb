class AddPlatformAndGenreToChats < ActiveRecord::Migration[8.1]
  def change
    add_column :chats, :platform, :string
    add_column :chats, :genre, :string
  end
end
