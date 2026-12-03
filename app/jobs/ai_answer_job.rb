class AiAnswerJob < ApplicationJob
  queue_as :default

  def perform(chat)
    chat.generate_ai_answer!
  end
end
