class OpenaiResponseJob < ApplicationJob
  # Rails 8의 Solid Queue 사용
  queue_as :default
  
  def perform(session_id, user_message)
    # 세션의 기존 메시지들 가져오기
    messages = ChatMessage.by_session(session_id)
                         .chronological
                         .limit(10) # 최근 10개 메시지만 컨텍스트로 사용
                         .map { |msg| { role: msg.role, content: msg.content } }
    
    # 새로운 사용자 메시지 추가
    messages << { role: "user", content: user_message }
    
    # OpenAI 서비스 호출
    openai_service = OpenaiService.new
    result = openai_service.generate_response(messages, session_id)
    
    if result[:success]
      # Turbo Stream으로 실시간 응답 전송
      ActionCable.server.broadcast(
        "chat_#{session_id}",
        {
          type: "message",
          content: result[:content],
          role: "assistant",
          timestamp: Time.current.strftime("%H:%M")
        }
      )
    else
      # 에러 메시지 전송
      ActionCable.server.broadcast(
        "chat_#{session_id}",
        {
          type: "error",
          content: result[:error]
        }
      )
    end
    
  rescue => e
    Rails.logger.error "OpenaiResponseJob 오류: #{e.message}"
    
    # 에러 상황에서도 사용자에게 알림
    ActionCable.server.broadcast(
      "chat_#{session_id}",
      {
        type: "error",
        content: "죄송합니다. 일시적인 오류가 발생했습니다. 잠시 후 다시 시도해주세요."
      }
    )
  end
end
