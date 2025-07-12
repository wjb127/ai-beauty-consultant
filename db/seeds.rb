# Rails 8 시드 데이터
# 관리자 사용자 생성
admin_user = User.find_or_create_by(email_address: "admin@clearbeauty.ai") do |user|
  user.password = "password123"
  user.admin = true
end

puts "관리자 사용자가 생성되었습니다: #{admin_user.email_address}"
puts "비밀번호: password123"

# 샘플 사전예약 데이터
sample_emails = [
  "user1@example.com",
  "user2@example.com", 
  "user3@example.com",
  "user4@example.com",
  "user5@example.com"
]

sample_emails.each do |email|
  EarlyAccess.find_or_create_by(email: email) do |signup|
    signup.privacy_consent = true
    signup.marketing_consent = [true, false].sample
  end
end

puts "#{sample_emails.length}개의 샘플 사전예약 데이터가 생성되었습니다."

# 샘플 채팅 메시지 (데모용)
sample_sessions = ["session_1", "session_2", "session_3"]

sample_sessions.each do |session_id|
  # 사용자 메시지
  ChatMessage.find_or_create_by(
    session_id: session_id,
    content: "쌍꺼풀 수술 비용이 궁금해요",
    role: "user"
  )
  
  # AI 응답
  ChatMessage.find_or_create_by(
    session_id: session_id,
    content: "쌍꺼풀 수술 비용은 병원과 수술 방법에 따라 다르지만, 일반적으로 150만원~300만원 정도입니다. 절개법과 비절개법의 차이, 재수술 여부 등에 따라 가격이 달라집니다.",
    role: "assistant"
  )
end

puts "#{sample_sessions.length}개의 샘플 채팅 세션이 생성되었습니다."

puts "시드 데이터 생성 완료!"
puts "관리자 로그인: admin@clearbeauty.ai / password123"
