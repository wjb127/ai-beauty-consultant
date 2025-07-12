class Admin::DashboardController < ApplicationController
  # Rails 8 Authentication 사용
  before_action :authenticate_user!
  before_action :require_admin
  
  def index
    # 관리자 대시보드 데이터
    @stats = {
      total_signups: EarlyAccess.total_count,
      marketing_consent: EarlyAccess.marketing_consent_count,
      total_chat_sessions: ChatMessage.select(:session_id).distinct.count,
      total_messages: ChatMessage.count
    }
    
    # 최근 사전예약 목록
    @recent_signups = EarlyAccess.recent.limit(10)
    
    # 채팅 통계
    @chat_stats = ChatMessage.group(:session_id)
                            .group(:role)
                            .count
                            .transform_keys { |k| k.join('_') }
    
    respond_to do |format|
      format.html
      format.csv { send_csv_data }
    end
  end
  
  private
  
  def send_csv_data
    csv_data = generate_csv
    send_data csv_data, 
              filename: "early_access_#{Date.current.strftime('%Y%m%d')}.csv",
              type: 'text/csv'
  end
  
  def generate_csv
    require 'csv'
    
    CSV.generate(headers: true) do |csv|
      csv << ['이메일', '개인정보동의', '마케팅동의', '가입일시']
      
      EarlyAccess.recent.find_each do |signup|
        csv << [
          signup.email,
          signup.privacy_consent ? 'Y' : 'N',
          signup.marketing_consent ? 'Y' : 'N',
          signup.created_at.strftime('%Y-%m-%d %H:%M:%S')
        ]
      end
    end
  end
end
