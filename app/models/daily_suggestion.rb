class DailySuggestion < ApplicationRecord
  validates :game_title, :suggested_on, presence: true

  scope :for_today, -> { where(suggested_on: Date.current) }
end
