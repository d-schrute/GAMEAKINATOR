class ChatsController < ApplicationController
  def index
    @chats = current_user.chats.order(updated_at: :desc)
  end

  def destroy
    @chat = current_user.chats.find(params[:id])
    @chat.destroy
    redirect_to chats_path, status: :see_other
  end

  def new
  end

  def create
    content = params[:content]

    if content.blank?
      redirect_to new_chat_path, alert: "Write your first message !"
      return
    end

    @chat = current_user.chats.create(title: content.truncate(40))
    @chat.messages.create(role: "user", content: content)
    redirect_to chat_path(@chat)
  end

  def show
    @chat = current_user.chats.find(params[:id])
    @messages = @chat.messages.order(:created_at)
  end
end
