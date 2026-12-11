require "rails_helper"

RSpec.describe "DIY entry point redirects", type: :request do
  ["/diy", "/diy/email"].each do |entry_path|
    describe entry_path do
      it "keeps the locale and the outreach tag" do
        get "/es#{entry_path}?s=foo"
        expect(response).to redirect_to("/es/diy/qualifications?s=foo")
      end

      it "keeps the outreach tag in English" do
        get "/en#{entry_path}?s=statenj22"
        expect(response).to redirect_to("/en/diy/qualifications?s=statenj22")
      end

      it "keeps every query param" do
        get "/en#{entry_path}?source=test&utm_campaign=w2"
        expect(response).to redirect_to("/en/diy/qualifications?source=test&utm_campaign=w2")
      end

      it "does not add a trailing ? when there is no query string" do
        get "/es#{entry_path}"
        expect(response).to redirect_to("/es/diy/qualifications")
      end

      it "defaults to English when no locale is given" do
        get entry_path
        expect(response).to redirect_to("/en/diy/qualifications")
      end

      it "cannot be pointed at another host through query params" do
        get "/en#{entry_path}?only_path=false&host=evil.example.com"
        expect(URI.parse(response.location).host).to eq("www.example.com")
        expect(URI.parse(response.location).path).to eq("/en/diy/qualifications")
      end

      it "records the outreach tag once the redirect is followed" do
        get "/es#{entry_path}?s=foo"
        follow_redirect!
        expect(session[:source]).to eq("foo")
      end
    end
  end
end
