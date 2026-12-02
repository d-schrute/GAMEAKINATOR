class Chat < ApplicationRecord
  GENRES = %w[RPG Action Adventure FPS Racing Sports Strategy Horror Simulation Platformer].freeze
  PLATFORMS = %w[PC PS5 Xbox Switch Mobile].freeze

  belongs_to :user
  has_many :messages, dependent: :destroy
  has_many :recommendations, dependent: :destroy

  def with_recommendations?
    platform.present? && genre.present?
  end
end
