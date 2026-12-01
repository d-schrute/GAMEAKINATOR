class AddDislikedToRecommendations < ActiveRecord::Migration[8.1]
  def change
    add_column :recommendations, :disliked, :boolean, default: false
    add_column :recommendations, :liked, :boolean, default: false
    change_column :messages, :content, :text
  end
end
