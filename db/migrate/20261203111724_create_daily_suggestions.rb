class CreateDailySuggestions < ActiveRecord::Migration[8.1]

  def change
    create_table :daily_suggestions do |t|
      t.string :game_title
      t.string :genre
      t.string :platform
      t.text :reason
      t.string :image_url
      t.date :suggested_on

      t.timestamps
    end

    add_index :daily_suggestions, :suggested_on
  end
end
