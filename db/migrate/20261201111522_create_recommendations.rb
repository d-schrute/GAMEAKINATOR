class CreateRecommendations < ActiveRecord::Migration[8.1]
  def change
    create_table :recommendations do |t|
      t.string :platform
      t.string :genre
      t.string :game_title
      t.references :chat, null: false, foreign_key: true

      t.timestamps
    end
  end
end
