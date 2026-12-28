require "rails_helper"

RSpec.describe Portal::PortalController, type: :controller do
  describe "#current_intake" do
    let(:session_intake) { create :intake }
    let(:client) { create :client, intake: (build :intake) }

    before do
      session[:intake_id] = session_intake.id
    end

    context "when the client is authenticated" do
      before do
        sign_in client, scope: :client
      end

      it "is the clients intake" do
        expect(subject.current_intake).to eq client.intake
      end
    end

    context "when the client is not authenticated" do
      it "is nil" do
        expect(subject.current_intake).to eq nil
      end
    end
  end

  describe "#home" do
    it_behaves_like :a_get_action_for_authenticated_clients_only, action: :home
    it_behaves_like :a_get_action_redirects_for_show_still_needs_help_clients, action: :home

    context "as an authenticated client" do
      before do
        sign_in client
      end

      let(:client) { create :client, intake: (build :intake) }

      before do
        create :tax_return, :intake_in_progress, year: (MultiTenantService.new(:gyr).current_tax_year - 2), client: client
        create :tax_return, :prep_ready_for_prep, year: (MultiTenantService.new(:gyr).current_tax_year - 1), client: client
        create :gyr_tax_return, :intake_ready_for_call, client: client
      end

      it "is ok" do
        get :home

        expect(response).to be_ok
      end

      it "loads the client tax returns in desc order" do
        get :home

        expect(assigns(:tax_returns).map(&:year)).to eq [MultiTenantService.new(:gyr).current_tax_year, (MultiTenantService.new(:gyr).current_tax_year - 1), (MultiTenantService.new(:gyr).current_tax_year - 2)]
        expect(assigns(:current_step)).to eq nil
      end

      context "Intercom messenger settings" do
        render_views

        let(:client) { create :client, vita_partner: create(:site, name: "O'Brien & Co Site"), intake: (build :intake) }

        it "sends the client's Hub account details to Intercom" do
          get :home

          settings_json = response.body[/Object\.assign\(intercomSettings, (\{.*?\})\);/, 1]
          settings = JSON.parse(settings_json)
          expect(settings).to include(
            "user_id" => client.id.to_s,
            "user_hash" => IntercomService.generate_user_hash(client.id),
            "account_status" => "Intake/Ready for call",
            "account_status_tax_year" => MultiTenantService.new(:gyr).current_tax_year,
            "tax_team" => "O'Brien & Co Site",
          )
          expect(settings["hub_link"]).to end_with "/hub/clients/#{client.id}"
          expect(settings["last_status_change_at"]).to be_a Integer
        end
      end
    end
  end
end
