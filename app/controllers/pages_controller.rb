class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: :home

  def home
    @daily_suggestions = todays_suggestions

    if @daily_suggestions.empty?
      DailySuggestionsGenerator.new.call
      @daily_suggestions = todays_suggestions
    end
  rescue StandardError => e
    Rails.logger.error("Daily suggestions failed: #{e.message}")
    @daily_suggestions = []
  end

  private

  def todays_suggestions
    DailySuggestion.for_today.order(:created_at).limit(6)
  end
end
