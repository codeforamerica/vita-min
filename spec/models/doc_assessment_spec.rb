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

    it "is :needs_review when the document is still an attachment, even if Smart Scan agrees" do
      attachment = create(:document, document_type: DocumentTypes::EmailAttachment.key)
      expect(build(:doc_assessment, :pass, document: attachment).smart_scan_label).to eq(:needs_review)
    end

    it "is :pass when a volunteer confirmed an attachment" do
      attachment = create(:document, document_type: DocumentTypes::TextMessageAttachment.key)
      expect(build(:doc_assessment, :pass, confirmed: true, document: attachment).smart_scan_label).to eq(:pass)
    end

    it "is nil while the scan is pending" do
      expect(build(:doc_assessment, document: document).smart_scan_label).to be_nil
    end

    it "is nil while the scan is processing" do
      expect(build(:doc_assessment, :processing, document: document).smart_scan_label).to be_nil
    end
  end
end
