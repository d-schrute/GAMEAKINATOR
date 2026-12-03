class ChatsController < ApplicationController
  def index
    @chats = current_user.chats.order(updated_at: :desc)
  end

  def destroy
    @chat = current_user.chats.find(params[:id])
    @chat.destroy
    redirect_to new_chat_path, notice: "Chat deleted", status: :see_other
  end

  def new
  end

  def create
    if params[:genre].present? || params[:platform].present?
      create_guided_chat
    else
      create_free_chat
    end
  end

  def show
    @chat = current_user.chats.find(params[:id])
    @messages = @chat.messages.order(:created_at)
  end

  private

  def create_free_chat
    content = params[:content]

    if content.blank?
      redirect_to new_chat_path, alert: "Write your first message!"
      return
    end


    @chat = current_user.chats.create(title: content.truncate(40))
    @chat.messages.create(role: "user", content: content)
    AiAnswerJob.perform_later(@chat)


    redirect_to chat_path(@chat)
  end

  def create_guided_chat
    if params[:genre].blank? || params[:platform].blank?
      redirect_to new_chat_path, alert: "Choose a genre and a platform!"
      return
    end
    @chat = current_user.chats.create(
      title: "#{params[:genre]} on #{params[:platform]}",
      genre: params[:genre],
      platform: params[:platform]
    )
    content = "I'm looking for a #{params[:genre]} game on #{params[:platform]}. #{params[:content]}".strip
    @chat.messages.create(role: "user", content: content)
    AiAnswerJob.perform_later(@chat)
    redirect_to chat_path(@chat)
  end
end
