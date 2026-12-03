class Chat < ApplicationRecord
  GENRES = %w[RPG Action Adventure FPS Racing Sports Strategy Horror Simulation Platformer].freeze
  PLATFORMS = %w[PC PS5 Xbox Switch Mobile].freeze

  SYSTEM_PROMPT = "You are GAMEAKINATOR, a video game expert.
                    Recommend games that fit what the user asks for and briefly explain why.
                    Keep your answers short and friendly. Be geeky and nerdy in a funny way."

  belongs_to :user
  has_many :messages, dependent: :destroy
  has_many :recommendations, dependent: :destroy

  def with_recommendations?
    platform.present? && genre.present?
  end

  def generate_ai_answer!
    llm_chat = RubyLLM.chat.with_instructions(system_prompt)

    history = messages.order(:created_at).to_a
    last_message = history.pop
    history.each do |msg|
      llm_chat.add_message(role: msg.role.to_sym, content: msg.content)
    end

    response = llm_chat.ask(last_message.content)
    messages.create!(role: "assistant", content: response.content)
  end

  private

  def system_prompt
    prompt = SYSTEM_PROMPT
    prompt += " The user is looking for a #{genre} game on #{platform}." if with_recommendations?
    prompt += " The user likes #{user.liked_game}." if user.liked_game.present?
    prompt += " The user dislikes #{user.disliked_game}." if user.disliked_game.present?
    prompt
  end
end
