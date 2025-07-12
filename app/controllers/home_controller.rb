class HomeController < ApplicationController
  def index
    # 랜딩페이지 표시
    @early_access = EarlyAccess.new
    @stats = {
      total_signups: EarlyAccess.total_count,
      marketing_consent: EarlyAccess.marketing_consent_count
    }
  end
end
