class EarlyAccess < ApplicationRecord
  # Rails 8의 normalizes 기능을 사용하여 이메일 정규화
  normalizes :email, with: ->(email) { email.strip.downcase }
  
  # 유효성 검증
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :privacy_consent, acceptance: true
  
  # 스코프 정의
  scope :with_marketing_consent, -> { where(marketing_consent: true) }
  scope :recent, -> { order(created_at: :desc) }
  
  # 통계 메서드
  def self.total_count
    count
  end
  
  def self.marketing_consent_count
    where(marketing_consent: true).count
  end
end
