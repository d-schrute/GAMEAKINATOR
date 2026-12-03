require "net/http"

class DailySuggestionsGenerator

  SCHEMA = {
    type: "object",
    properties: {
      games: {
        type: "array",
        items: {
          type: "object",
          properties: {
            title: { type: "string" },
            genre: { type: "string" },
            platform: { type: "string" },
            reason: { type: "string" }
          },
          required: %w[title genre platform reason],
          additionalProperties: false
        }
      }
    },
    required: ["games"],
    additionalProperties: false
  }.freeze

  def call
    ask_ai.first(6).map do |game|
      DailySuggestion.create!(
        game_title: game["title"],
        genre: game["genre"],
        platform: game["platform"],
        reason: game["reason"],
        image_url: fetch_image(game["title"]),
        suggested_on: Date.current
      )
    end
  end

  private

  def ask_ai
    already_suggested = DailySuggestion.order(created_at: :desc).limit(30).pluck(:game_title)

    prompt = "Suggest 6 varied, well-known video games for today's homepage " \
             "(mix genres and platforms). For each game, give a short one-sentence reason to play it."
    prompt += " Do not suggest these games: #{already_suggested.join(', ')}." if already_suggested.any?

    response = RubyLLM.chat.with_schema(SCHEMA).ask(prompt)
    content = response.content
    content = JSON.parse(content) if content.is_a?(String)
    content["games"]
  end

  def fetch_image(title)
    uri = URI("https://api.rawg.io/api/games")
    uri.query = URI.encode_www_form(key: ENV["RAWG_API_KEY"], search: title, page_size: 1)

    response = Net::HTTP.get_response(uri)
    return nil unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body).dig("results", 0, "background_image")
  rescue StandardError
    nil
  end
end
