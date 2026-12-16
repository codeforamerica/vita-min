require "rails_helper"

RSpec.describe Questions::VehicleCreditController do
  let(:intake) { create :intake, completed_yes_no_questions_at: nil }

  describe "#update" do
    before { sign_in intake.client }

    let(:params) do
      {
        vehicle_credit_form: {
          new_vehicle_purchased: "yes"
        }
      }
    end

    it "marks the completion of yes no questions and enqueues a job to create a preliminary 13614-C pdf", active_job: true do
      post :update, params: params

      expect(intake.reload.new_vehicle_purchased).to eq("yes")
      expect(intake.completed_yes_no_questions_at).to be_present
      expect(GenerateF13614cPdfJob).to have_been_enqueued.with(intake.id, "Preliminary 13614-C.pdf")
    end

    context "when the yes no questions were already completed" do
      let(:completed_at) { DateTime.new(2026, 2, 1, 12, 0, 0) }
      let(:intake) { create :intake, completed_yes_no_questions_at: completed_at }

      it "does not change the completion timestamp but still regenerates the preliminary 13614-C", active_job: true do
        post :update, params: params

        expect(intake.reload.completed_yes_no_questions_at).to eq completed_at
        expect(GenerateF13614cPdfJob).to have_been_enqueued.with(intake.id, "Preliminary 13614-C.pdf")
      end
    end
  end
end
