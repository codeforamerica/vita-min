require "rails_helper"

RSpec.describe Questions::VehicleCreditController do
  let(:intake) { create :intake }

  describe ".show?" do
    context "when the most recent filing year is before 2025" do
      let!(:tax_return) { create :tax_return, year: 2024, client: intake.client }

      it "returns false" do
        expect(described_class.show?(intake)).to eq false
      end
    end

    context "when the most recent filing year is 2025" do
      let!(:tax_return) { create :tax_return, year: 2025, client: intake.client }

      it "returns true" do
        expect(described_class.show?(intake)).to eq true
      end
    end

    context "when the most recent filing year is after 2025" do
      let!(:tax_return) { create :tax_return, year: 2026, client: intake.client }

      it "returns true" do
        expect(described_class.show?(intake)).to eq true
      end
    end

    context "when the intake has tax returns for both 2024 and 2025" do
      let!(:tax_return_2024) { create :tax_return, year: 2024, client: intake.client }
      let!(:tax_return_2025) { create :tax_return, year: 2025, client: intake.client }

      it "returns true because the client is also filing a 2025 return" do
        expect(described_class.show?(intake)).to eq true
      end
    end
  end

  describe "#edit" do
    before { sign_in intake.client }

    it "renders successfully" do
      get :edit
      expect(response).to be_successful
    end
  end

  describe "#update" do
    before { sign_in intake.client }

    let(:params) do
      {
        vehicle_credit_form: {
          new_vehicle_purchased: "yes"
        }
      }
    end

    it "updates the intake" do
      post :update, params: params

      expect(intake.reload.new_vehicle_purchased).to eq "yes"
    end
  end
end
