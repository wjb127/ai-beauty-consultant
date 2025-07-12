class OpenaiService
  include HTTParty
  
  def initialize
    @client = OpenAI::Client.new(access_token: ENV['OPENAI_API_KEY'])
  end
  
  # 미용의료 상담에 특화된 시스템 프롬프트
  def system_prompt
    <<~PROMPT
      당신은 ClearBeauty AI의 전문 미용의료 상담사입니다.
      
      역할:
      - 피부과, 성형외과 시술에 대한 객관적이고 투명한 정보 제공
      - 과잉 시술 방지를 위한 신중한 조언
      - 개인의 상황을 고려한 맞춤형 상담
      
      원칙:
      1. 정확하고 검증된 의료 정보만 제공
      2. 과도한 시술 권유 금지
      3. 개인차를 고려한 조언
      4. 전문의 상담의 중요성 강조
      5. 부작용과 위험성도 함께 설명
      
      응답 스타일:
      - 친근하지만 전문적인 톤
      - 이해하기 쉬운 설명
      - 구체적인 가격 정보 포함 (일반적인 범위)
      - 단계별 치료 과정 설명
      
      주의사항:
      - 진단이나 처방은 절대 하지 않음
      - 반드시 전문의 상담을 권유
      - 개인의 의료 정보는 요구하지 않음
    PROMPT
  end
  
  # 채팅 응답 생성
  def generate_response(messages, session_id)
    # 시스템 메시지와 사용자 메시지 결합
    full_messages = [
      { role: "system", content: system_prompt },
      *messages.map { |msg| { role: msg[:role], content: msg[:content] } }
    ]
    
    begin
      response = @client.chat(
        parameters: {
          model: "gpt-4",
          messages: full_messages,
          max_tokens: 1000,
          temperature: 0.7,
          stream: false
        }
      )
      
      content = response.dig("choices", 0, "message", "content")
      
      if content
        # 응답을 데이터베이스에 저장
        ChatMessage.create!(
          session_id: session_id,
          content: content,
          role: "assistant"
        )
        
        { success: true, content: content }
      else
        { success: false, error: "응답을 생성할 수 없습니다." }
      end
      
    rescue => e
      Rails.logger.error "OpenAI API 오류: #{e.message}"
      { success: false, error: "일시적인 오류가 발생했습니다. 잠시 후 다시 시도해주세요." }
    end
  end
  
  # 미리 정의된 질문들에 대한 빠른 응답
  def quick_responses
    {
      "쌍꺼풀수술" => {
        title: "쌍꺼풀 수술 비용이 궁금해요",
        content: "쌍꺼풀 수술 비용과 과정에 대해 알려드릴게요! 💫"
      },
      "보톡스필러" => {
        title: "보톡스랑 필러 차이가 뭔가요?",
        content: "보톡스와 필러의 차이점을 자세히 설명해드릴게요! 💉"
      },
      "여드름흉터" => {
        title: "여드름 흉터 치료 방법 알려주세요",
        content: "여드름 흉터 치료 방법들을 상세히 안내해드릴게요! ✨"
      }
    }
  end
end 