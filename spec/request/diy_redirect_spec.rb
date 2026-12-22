require "rails_helper"

RSpec.describe "DIY entry point redirects", type: :request do
  describe "/filemyself" do
    it "keeps the locale and the outreach tag" do
      get "/es/filemyself?s=foo"
      expect(response).to redirect_to("/es/filemyself/qualifications?s=foo")
    end

    it "keeps the outreach tag in English" do
      get "/en/filemyself?s=statenj22"
      expect(response).to redirect_to("/en/filemyself/qualifications?s=statenj22")
    end

    it "keeps every query param" do
      get "/en/filemyself?source=test&utm_campaign=w2"
      expect(response).to redirect_to("/en/filemyself/qualifications?source=test&utm_campaign=w2")
    end

    it "does not add a trailing ? when there is no query string" do
      get "/es/filemyself"
      expect(response).to redirect_to("/es/filemyself/qualifications")
    end

    it "defaults to English when no locale is given" do
      get "/filemyself"
      expect(response).to redirect_to("/en/filemyself/qualifications")
    end

    it "cannot be pointed at another host through query params" do
      get "/en/filemyself?only_path=false&host=evil.example.com"
      expect(URI.parse(response.location).host).to eq("www.example.com")
      expect(URI.parse(response.location).path).to eq("/en/filemyself/qualifications")
    end

    it "records the outreach tag once the redirect is followed" do
      get "/es/filemyself?s=foo"
      follow_redirect!
      expect(session[:source]).to eq("foo")
    end
  end

  describe "legacy /diy redirects" do
    ["/diy", "/diy/email"].each do |entry_path|
      describe entry_path do
        it "permanently redirects to /filemyself preserving locale and query string" do
          get "/es#{entry_path}?s=foo"
          expect(response).to have_http_status(:moved_permanently)
          expect(response).to redirect_to("/es/filemyself?s=foo")
        end

        it "permanently redirects without query string" do
          get "/en#{entry_path}"
          expect(response).to have_http_status(:moved_permanently)
          expect(response).to redirect_to("/en/filemyself")
        end
      end
    end

    {
      "/diy/qualifications" => "/filemyself/qualifications",
      "/diy/file_yourself" => "/filemyself/file-yourself",
      "/diy/diy_initial_info" => "/filemyself/initial-info",
      "/diy/diy_notification_preference" => "/filemyself/notification-preference",
      "/diy/diy_email_address" => "/filemyself/email-address",
      "/diy/continue_to_fsa" => "/filemyself/continue-to-fsa",
      "/diy/click_fsa_link" => "/filemyself/click-fsa-link",
    }.each do |old_path, new_path|
      it "permanently redirects #{old_path} to #{new_path}" do
        get "/en#{old_path}"
        expect(response).to have_http_status(:moved_permanently)
        expect(response).to redirect_to("/en#{new_path}")
      end
    end
  end
end
