require "rails_helper"

RSpec.describe RedirectsController, type: :controller do
  describe "GET #outreach" do

    it "redirects to the outreach URL with the default language" do
      get :outreach, params: { locale: nil }

      expect(response).to redirect_to(
                            "http://test.host/en?utm_campaign=w1&utm_medium=sms&utm_source=gyr"
                          )
    end

    context "when locale is english" do
      it "redirects to the english outreach URL" do
        get :outreach, params: { locale: :en }

        expect(response).to redirect_to(
                              "http://test.host/en?utm_campaign=w1&utm_medium=sms&utm_source=gyr"
                            )
      end
    end

    context "when locale is spanish" do
      it "redirects to the spanish outreach URL" do
        get :outreach, params: { locale: :es }

        expect(response).to redirect_to(
                              "http://test.host/es?utm_campaign=w1&utm_medium=sms&utm_source=gyr"
                            )
      end
    end

    context "when medium is email" do
      it "redirects to the spanish outreach URL" do
        get :gyr_outreach, params: { medium: "email" }

        expect(response).to redirect_to(
                              "http://test.host/en?utm_campaign=w2&utm_medium=email&utm_source=gyr"
                            )
      end
    end

    it "returns a 302 status" do
      get :outreach

      expect(response).to have_http_status(:found)
    end
  end

  describe "GET #simplefile_nj_refund" do
    it "redirects to the SimpleFile NJ refund status FAQ" do
      get :simplefile_nj_refund, params: { locale: nil }

      expect(response).to redirect_to("http://test.host/en/faq/simplefile_new_jersey/refund_status_update")
    end

    context "when locale is spanish" do
      it "redirects to the spanish FAQ page" do
        get :simplefile_nj_refund, params: { locale: :es }

        expect(response).to redirect_to("http://test.host/es/faq/simplefile_new_jersey/refund_status_update")
      end
    end
  end
end
