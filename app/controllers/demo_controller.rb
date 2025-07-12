class DemoController < ApplicationController
  before_action :generate_session_id
  
  def index
    # 데모 페이지 표시
    @session_id = current_chat_session
    @messages = ChatMessage.by_session(@session_id).chronological
    @quick_responses = OpenaiService.new.quick_responses
  end
  
  def create
    session_id = current_chat_session
    user_message = params[:message]
    
    # 세션당 메시지 수 제한 확인
    if ChatMessage.session_limit_exceeded?(session_id)
      render json: { 
        error: "체험 한도(5회)를 초과했습니다. 정식 서비스 출시를 기다려주세요!" 
      }, status: :unprocessable_entity
      return
    end
    
    # 사용자 메시지 저장
    chat_message = ChatMessage.create!(
      session_id: session_id,
      content: user_message,
      role: "user"
    )
    
    # OpenAI 응답 Job을 큐에 추가 (Rails 8 Solid Queue 사용)
    OpenaiResponseJob.perform_later(session_id, user_message)
    
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.append("messages", partial: "demo/message", 
            locals: { message: chat_message }),
          turbo_stream.replace("message_form", partial: "demo/message_form"),
          turbo_stream.append("messages", partial: "demo/typing_indicator")
        ]
      end
      format.json { render json: { status: "processing" } }
    end
  end
  
  def quick_response
    session_id = current_chat_session
    response_key = params[:key]
    
    # 세션당 메시지 수 제한 확인
    if ChatMessage.session_limit_exceeded?(session_id)
      render json: { 
        error: "체험 한도(5회)를 초과했습니다. 정식 서비스 출시를 기다려주세요!" 
      }, status: :unprocessable_entity
      return
    end
    
    openai_service = OpenaiService.new
    quick_response = openai_service.quick_responses[response_key]
    
    if quick_response
      # 사용자 메시지로 저장
      user_message = ChatMessage.create!(
        session_id: session_id,
        content: quick_response[:title],
        role: "user"
      )
      
      # OpenAI Job 실행
      OpenaiResponseJob.perform_later(session_id, quick_response[:title])
      
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.append("messages", partial: "demo/message", 
              locals: { message: user_message }),
            turbo_stream.append("messages", partial: "demo/typing_indicator")
          ]
        end
      end
    else
      render json: { error: "Invalid response key" }, status: :bad_request
    end
  end
end
