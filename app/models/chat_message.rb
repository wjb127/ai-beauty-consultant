class ChatMessage < ApplicationRecord
  # 유효성 검증
  validates :session_id, presence: true
  validates :content, presence: true
  validates :role, presence: true, inclusion: { in: %w[user assistant] }
  
  # 스코프 정의
  scope :by_session, ->(session_id) { where(session_id: session_id) }
  scope :user_messages, -> { where(role: 'user') }
  scope :assistant_messages, -> { where(role: 'assistant') }
  scope :chronological, -> { order(:created_at) }
  
  # 세션별 메시지 수 제한 확인
  def self.session_message_count(session_id)
    where(session_id: session_id, role: 'user').count
  end
  
  def self.session_limit_exceeded?(session_id, limit = 5)
    session_message_count(session_id) >= limit
  end
end
