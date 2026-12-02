class MessagesController < ApplicationController
  def create
    @chat = current_user.chats.find(params[:chat_id])
    @message = @chat.messages.new(message_params)
    @message.role = "user"

    if @message.save
      @assistant_message = @chat.generate_ai_answer!

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to chat_path(@chat)}
      end
    else
      redirect_to chat_path(@chat), alert: "The message can't be empty"
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
