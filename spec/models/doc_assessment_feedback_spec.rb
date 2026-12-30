# == Schema Information
#
# Table name: doc_assessment_feedbacks
#
#  id                :bigint           not null, primary key
#  feedback          :integer          default("unfilled"), not null
#  feedback_notes    :text
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  doc_assessment_id :bigint           not null
#  user_id           :bigint           not null
#
# Indexes
#
#  index_doc_assessment_feedbacks_on_doc_assessment_id  (doc_assessment_id)
#  index_doc_assessment_feedbacks_on_user_id            (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (doc_assessment_id => doc_assessments.id)
#  fk_rails_...  (user_id => users.id)
#
require 'rails_helper'

shared_context 'doc_1' do
 let!(:document) { 
    create(:document, intake_id: 2814, display_name: 'broccoli') }
  let!(:doc_assessment) {
    create(:doc_assessment, document: document,
           result_json: {suggested_document_type: 'Passport'}) }
  let!(:doc_assessment_feedback) {
    create(:doc_assessment_feedback, doc_assessment: doc_assessment) }
end

shared_context 'doc_2' do
  let!(:document_2) {
    create(:document, intake_id: 2814, display_name: 'spinach') }
  let!(:doc_assessment_2) { 
      create(:doc_assessment, document: document_2,
              result_json: {suggested_document_type: 'Passport'}) }
  let!(:doc_assessment_feedback_2) {
    create(:doc_assessment_feedback, doc_assessment: doc_assessment_2) }
end

RSpec.describe DocAssessmentFeedback do
  describe 'post_processing' do
    context 'when feedback is correct' do
      include_context 'doc_1'
      it 'updates the display_name' do
        doc_assessment_feedback.update!(feedback: :correct)
        expect(document.reload.display_name).to eq('Passport')
      end
    end

    context 'when feedback is correct and there are more than one of this display_name for this intake' do
      include_context 'doc_1'
      include_context 'doc_2'
      it 'updates the display_name which includes a numeric suffix' do
        doc_assessment_feedback.update!(feedback: :correct)
        doc_assessment_feedback_2.update!(feedback: :correct)
        expect(document_2.reload.display_name).to eq('Passport 2')
      end
    end
  end

  describe "callbacks" do
    describe "after_commit" do
      let(:document) { create(:document, document_type: DocumentTypes::SsnItin.key) }

      context "when feedback is correct and the suggested document type differs from the current document type" do
        let!(:doc_assessment) do
          create(
            :doc_assessment,
            document: document,
            result_json: {
              "suggested_document_type" => DocumentTypes::PrimaryIdentification::DriversLicense.key
            },
            raw_response_json: {}
          )
        end

        it "updates the document type to the suggested document type" do
          create(
            :doc_assessment_feedback,
            doc_assessment: doc_assessment,
            feedback: :correct
          )

          expect(document.reload.document_type).to eq(DocumentTypes::PrimaryIdentification::DriversLicense.key)
        end
      end

      context "when feedback is correct but the suggested document type matches the current document type" do
        let!(:doc_assessment) do
          create(
            :doc_assessment,
            document: document,
            result_json: {
              "suggested_document_type" => DocumentTypes::SsnItin.key
            },
            raw_response_json: {}
          )
        end

        it "does not change the document type" do
          expect {
            create(
              :doc_assessment_feedback,
              doc_assessment: doc_assessment,
              feedback: :correct
            )
          }.not_to change { document.reload.document_type }
        end
      end

      context "when feedback is correct (green check)" do
        include ActiveJob::TestHelper

        let!(:doc_assessment) do
          create(
            :doc_assessment, :fail,
            document: document,
            result_json: {
              "matches_doc_type_verdict" => "fail",
              "suggested_document_type" => DocumentTypes::PrimaryIdentification::DriversLicense.key
            }
          )
        end
        let(:user) { create(:user) }

        before { clear_enqueued_jobs }

        it "confirms the assessment without recording a partner review" do
          create(:doc_assessment_feedback, doc_assessment: doc_assessment, feedback: :correct)

          expect(doc_assessment.reload.confirmed).to eq(true)
          expect(doc_assessment.review).to be_nil
          expect(doc_assessment.smart_scan_label).to eq(:pass)
        end

        it "does not re-run Smart Scan when the type is changed afterwards" do
          create(:doc_assessment_feedback, doc_assessment: doc_assessment, feedback: :correct)

          expect {
            Document.find(document.id).update!(document_type: DocumentTypes::SsnItin.key)
          }.not_to have_enqueued_job(DocScreenerJob)
          expect(doc_assessment.reload.smart_scan_label).to eq(:pass)
        end

        context "after a partner already changed the type" do
          let!(:review) { create(:doc_assessment_review, doc_assessment: doc_assessment, user: user) }

          it "keeps the label Pass and the review unchanged, and does not re-run Smart Scan" do
            expect {
              create(:doc_assessment_feedback, doc_assessment: doc_assessment, feedback: :correct)
            }.not_to have_enqueued_job(DocScreenerJob)

            doc_assessment.reload
            expect(doc_assessment.confirmed).to eq(true)
            expect(doc_assessment.smart_scan_label).to eq(:pass)
            expect(doc_assessment.review).to eq(review)
            expect(review.reload.new_document_type).to eq(DocumentTypes::Employment.key)
          end
        end
      end

      context "when feedback is incorrect" do
        let!(:doc_assessment) do
          create(
            :doc_assessment,
            document: document,
            result_json: {
              "suggested_document_type" => DocumentTypes::PrimaryIdentification::DriversLicense.key
            },
            raw_response_json: {}
          )
        end

        it "does not update the document type" do
          expect {
            create(
              :doc_assessment_feedback,
              doc_assessment: doc_assessment,
              feedback: :incorrect
            )
          }.not_to change { document.reload.document_type }
        end
      end
    end
  end
end
