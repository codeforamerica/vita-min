require "rails_helper"

RSpec.describe Questions::EnergyEfficientPurchasesController do
  let(:intake) { create :intake, completed_yes_no_questions_at: nil }

  describe ".show?" do
    context "when the client is only filing for 2026" do
      before { create :tax_return, client: intake.client, year: 2026 }

      it "returns false" do
        expect(described_class.show?(intake)).to eq false
      end
    end

    context "when the client is filing for a year before 2026" do
      before do
        create :tax_return, client: intake.client, year: 2026
        create :tax_return, client: intake.client, year: 2025
      end

      it "returns true" do
        expect(described_class.show?(intake)).to eq true
      end
    end
  end

  describe "#edit" do
    before { sign_in intake.client }

    context "when the question should not be shown" do
      before { create :tax_return, client: intake.client, year: 2026 }

      it "redirects to the next question" do
        get :edit

        expect(response).to redirect_to Questions::VehicleCreditController.to_path_helper
      end
    end

    context "when the question should be shown" do
      render_views

      before do
        create :tax_return, client: intake.client, year: 2026
        create :tax_return, client: intake.client, year: 2024
      end

      it "asks about the most recent year before 2026" do
        get :edit

        expect(response).to be_ok
        expect(response.body).to include "In 2024, did you purchase energy efficient home items?"
      end
    end
  end

  describe "#update" do
    before do
      sign_in intake.client
      create :tax_return, client: intake.client, year: 2025
    end

    let(:params) do
      {
        energy_efficient_purchases_form: {
          bought_energy_efficient_items: "yes"
        }
      }
    end

    it "saves the answer without marking the yes/no questions complete", active_job: true do
      post :update, params: params

      expect(intake.reload.bought_energy_efficient_items).to eq("yes")
      expect(intake.completed_yes_no_questions_at).to be_nil
      expect(GenerateF13614cPdfJob).not_to have_been_enqueued
      expect(response).to redirect_to Questions::VehicleCreditController.to_path_helper
    end
  end
end
