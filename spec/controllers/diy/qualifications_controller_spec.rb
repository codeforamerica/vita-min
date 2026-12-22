require "rails_helper"

RSpec.describe Diy::QualificationsController do
  describe "#edit" do
    before do
      allow(controller).to receive(:open_for_diy?).and_return(open_for_diy)
    end

    context "when app if open for DIY" do
      let(:open_for_diy) { true }

      it "is 200 OK 👍" do
        get :edit

        expect(response).to be_ok
      end
    end

    context "when app is closed for DIY" do
      let(:open_for_diy) { false }

      it "redirects to the root path" do
        get :edit

        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "redirects", type: :request do
    it "redirects from /filemyself to qualifications" do
      get "/en/filemyself"
      expect(response).to redirect_to Diy::QualificationsController.to_path_helper
    end

    it "permanently redirects from /diy to /filemyself" do
      get "/en/diy"
      expect(response).to have_http_status(:moved_permanently)
      expect(response).to redirect_to "/en/filemyself"
    end

    it "permanently redirects from /diy/email to /filemyself" do
      get "/en/diy/email"
      expect(response).to have_http_status(:moved_permanently)
      expect(response).to redirect_to "/en/filemyself"
    end

    it "permanently redirects from /diy/qualifications to /filemyself/qualifications" do
      get "/en/diy/qualifications"
      expect(response).to have_http_status(:moved_permanently)
      expect(response).to redirect_to "/en/filemyself/qualifications"
    end

    it "preserves query strings on redirects" do
      get "/en/diy/qualifications?source=email"
      expect(response).to have_http_status(:moved_permanently)
      expect(response).to redirect_to "/en/filemyself/qualifications?source=email"
    end
  end
end
