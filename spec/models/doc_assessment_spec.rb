# == Schema Information
#
# Table name: doc_assessments
#
#  id                :bigint           not null, primary key
#  confirmed         :boolean
#  error             :text
#  prompt_version    :string           default("v1"), not null
#  raw_response_json :jsonb            not null
#  result_json       :jsonb            not null
#  status            :string           default("pending"), not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  document_id       :bigint           not null
#  input_blob_id     :bigint           not null
#  model_id          :string
#
# Indexes
#
#  index_doc_assessments_on_document_id  (document_id)
#
# Foreign Keys
#
#  fk_rails_...  (document_id => documents.id)
#
require "rails_helper"

RSpec.describe DocAssessment, type: :model do
  describe "#smart_scan_status" do
    let(:document) { create(:document) }

    context "when matches_doc_type_verdict is 'pass'" do
      let(:assessment) do
        described_class.new(
          document: document,
          result_json: { "matches_doc_type_verdict" => "pass" }
        )
      end

      it "returns 'pass'" do
        expect(assessment.smart_scan_status).to eq("pass")
      end
    end

    context "when matches_doc_type_verdict is present but not 'pass'" do
      let(:assessment) do
        described_class.new(
          document: document,
          result_json: { "matches_doc_type_verdict" => "fail" }
        )
      end

      it "returns 'fail'" do
        expect(assessment.smart_scan_status).to eq("fail")
      end
    end

    context "when matches_doc_type_verdict is present but not 'pass' but also user confirmed correct" do
      # in other words, screener-predicted type does not match client-selected type,
      # but partner confirms that the screener's suggested_document_type is correct
      let(:assessment) do
        described_class.new(
          document: document,
          result_json: { "matches_doc_type_verdict" => "fail" },
          confirmed: true
        )
      end

      it "returns 'pass'" do
        expect(assessment.smart_scan_status).to eq("pass")
      end
    end

    context "when matches_doc_type_verdict is nil" do
      let(:assessment) do
        described_class.new(
          document: document,
          result_json: {}
        )
      end

      it "returns 'attention'" do
        expect(assessment.smart_scan_status).to eq("attention")
      end
    end

    context "when result_json itself is nil" do
      let(:assessment) do
        described_class.new(
          document: document,
          result_json: nil
        )
      end

      it "returns 'attention'" do
        expect(assessment.smart_scan_status).to eq("attention")
      end
    end
  end

  describe "#smart_scan_label" do
    let(:document) { create(:document) }

    it "is :pass when Smart Scan agrees with the client" do
      expect(build(:doc_assessment, :pass, document: document).smart_scan_label).to eq(:pass)
    end

    it "is :pass when a volunteer confirmed a failed verdict" do
      expect(build(:doc_assessment, :fail, confirmed: true, document: document).smart_scan_label).to eq(:pass)
    end

    it "is :needs_review when Smart Scan disagrees with the client" do
      expect(build(:doc_assessment, :fail, document: document).smart_scan_label).to eq(:needs_review)
    end

    it "is :needs_review when Smart Scan finished without a verdict" do
      expect(build(:doc_assessment, :attention, document: document).smart_scan_label).to eq(:needs_review)
    end

    it "is :needs_review when Smart Scan could not analyze the document" do
      expect(build(:doc_assessment, :failed, document: document).smart_scan_label).to eq(:needs_review)
    end

    it "is nil while the scan is pending" do
      expect(build(:doc_assessment, document: document).smart_scan_label).to be_nil
    end

    it "is nil while the scan is processing" do
      expect(build(:doc_assessment, :processing, document: document).smart_scan_label).to be_nil
    end

    context "when a Hub user changed the type of a Needs review document" do
      let(:user) { create(:user) }

      [:fail, :attention, :failed].each do |trait|
        it "is :pass for a #{trait} assessment and keeps Smart Scan's own result" do
          assessment = create(:doc_assessment, trait, document: document)
          original_result = assessment.result_json
          original_status = assessment.smart_scan_status
          create(:doc_assessment_review, doc_assessment: assessment, user: user)

          assessment.reload
          expect(assessment.smart_scan_label).to eq(:pass)
          expect(assessment.result_json).to eq(original_result)
          expect(assessment.smart_scan_status).to eq(original_status)
          expect(assessment.confirmed).to be_nil
        end
      end
    end
  end

  describe "#record_type_review!" do
    let(:document) { create(:document) }
    let(:user) { create(:user) }

    def record_review(assessment)
      assessment.record_type_review!(
        user: user,
        previous_document_type: DocumentTypes::CareProviderStatement.key,
        new_document_type: DocumentTypes::Employment.key
      )
    end

    [:fail, :attention, :failed].each do |trait|
      it "records who changed the type and the types before and after for a #{trait} assessment" do
        assessment = create(:doc_assessment, trait, document: document)

        expect { record_review(assessment) }.to change(DocAssessmentReview, :count).by(1)
        expect(assessment.review).to have_attributes(
          user: user,
          previous_document_type: DocumentTypes::CareProviderStatement.key,
          new_document_type: DocumentTypes::Employment.key
        )
        expect(assessment.review.created_at).to be_present
      end
    end

    it "does nothing for a Pass assessment" do
      assessment = create(:doc_assessment, :pass, document: document)

      expect { record_review(assessment) }.not_to change(DocAssessmentReview, :count)
    end

    it "does nothing for a confirmed (green check) assessment" do
      assessment = create(:doc_assessment, :fail, confirmed: true, document: document)

      expect { record_review(assessment) }.not_to change(DocAssessmentReview, :count)
    end

    it "does nothing while the scan is pending" do
      assessment = create(:doc_assessment, document: document)

      expect { record_review(assessment) }.not_to change(DocAssessmentReview, :count)
    end

    it "records only the first change" do
      assessment = create(:doc_assessment, :fail, document: document)
      record_review(assessment)

      expect {
        assessment.record_type_review!(
          user: create(:user),
          previous_document_type: DocumentTypes::Employment.key,
          new_document_type: DocumentTypes::Form1099Int.key
        )
      }.not_to change(DocAssessmentReview, :count)
      expect(assessment.reload.review).to have_attributes(user: user, new_document_type: DocumentTypes::Employment.key)
    end
  end
end
