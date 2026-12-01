class RemoveLikedDislikedFromRecommendations < ActiveRecord::Migration[8.1]
  def change
    remove_column :recommendations, :liked, :boolean, default: false
    remove_column :recommendations, :disliked, :boolean, default: false
  end
end
