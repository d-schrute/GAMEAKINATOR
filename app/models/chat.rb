class Chat < ApplicationRecord
  GENRES = %w[RPG Action Adventure FPS Racing Sports Strategy Horror Simulation Platformer].freeze
  PLATFORMS = %w[PC PS5 Xbox Switch Mobile].freeze

  SYSTEM_PROMPT = "You are GAMEAKINATOR, a video game expert.
                    Recommend games that fit what the user asks for and briefly explain why.
                    Keep your answers short and friendly. Be geeky and nerdy in a funny way."
  PAST_CHATS_LIMIT = 5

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
    prompt += past_chats_context
    prompt
  end

  def past_chats_context
    past_chats = user.chats
                     .where.not(id: id)
                     .order(updated_at: :desc)
                     .limit(PAST_CHATS_LIMIT)
                     .includes(:messages)
    return "" if past_chats.empty?

    summaries = past_chats.map do |chat|
      lines = chat.messages.sort_by(&:created_at).last(4).map do |msg|
        speaker = msg.role == "user" ? "User" : "You"
        "#{speaker}: #{msg.content.to_s.squish.truncate(300)}"
      end
      "Chat \"#{chat.title}\":\n#{lines.join("\n")}"
    end

    "\n\nHere are the user's previous conversations with you. " \
      "Use them to remember which games you already suggested and what the user thought of them. " \
      "Don't suggest the same games again unless the user asks for it.\n\n" \
      "#{summaries.join("\n\n")}"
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
