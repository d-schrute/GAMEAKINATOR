class Recommendation < ApplicationRecord
  belongs_to :chat
  validates :game_title, presence: true
end
