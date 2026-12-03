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
      next if msg.content.blank?

      llm_chat.add_message(role: msg.role.to_sym, content: msg.content)
    end

    assistant_message = messages.create!(role: "assistant", content: "")

    llm_chat.ask(last_message.content) do |chunk|
      next if chunk.content.blank?

      assistant_message.content += chunk.content
      broadcast_replace(assistant_message)
    end

    assistant_message.save!
    assistant_message
  end

  private

  def system_prompt
    prompt = SYSTEM_PROMPT
    prompt += " The user is looking for a #{genre} game on #{platform}." if with_recommendations?
    prompt += " The user likes #{user.liked_game}." if user.liked_game.present?
    prompt += " The user dislikes #{user.disliked_game}." if user.disliked_game.present?
    prompt
  end

  def broadcast_replace(message)
    Turbo::StreamsChannel.broadcast_replace_to(
      self,
      target: ActionView::RecordIdentifier.dom_id(message),
      partial: "messages/message",
      locals: { message: message }
    )
  end
end
