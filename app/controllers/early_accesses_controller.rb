class EarlyAccessesController < ApplicationController
  def create
    @early_access = EarlyAccess.new(early_access_params)
    
    respond_to do |format|
      if @early_access.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace("early_access_form", partial: "shared/success_message"),
            turbo_stream.replace("stats", partial: "shared/stats", locals: { 
              stats: { 
                total_signups: EarlyAccess.total_count,
                marketing_consent: EarlyAccess.marketing_consent_count
              }
            })
          ]
        end
        format.html { redirect_to root_path, notice: '사전예약이 완료되었습니다!' }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("early_access_form", 
            partial: "shared/early_access_form", 
            locals: { early_access: @early_access })
        end
        format.html { redirect_to root_path, alert: '오류가 발생했습니다.' }
      end
    end
  end
  
  private
  
  def early_access_params
    params.require(:early_access).permit(:email, :privacy_consent, :marketing_consent)
  end
end
