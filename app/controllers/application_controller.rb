class ApplicationController < ActionController::Base
  # Rails 8 Authentication 포함
  include Authentication
  
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has()
  allow_browser versions: :modern
  
  # CSRF 보호
  protect_from_forgery with: :exception
  
  # 세션 ID 생성 헬퍼
  def generate_session_id
    session[:chat_session_id] ||= SecureRandom.hex(16)
  end
  
  # 관리자 인증 확인
  def require_admin
    redirect_to root_path unless current_user&.admin?
  end
  
  private
  
  # 현재 채팅 세션 ID 반환
  def current_chat_session
    session[:chat_session_id]
  end
  
  helper_method :current_chat_session
end
