require "rails_helper"

RSpec.describe DocScreenerJob, type: :job do
  let(:document) { create :document, upload_path: Rails.root.join("spec", "fixtures", "files", "test-pdf.pdf") }
  let(:document_id) { document.id }
  let(:result_json) { { "confidence" => 0.99 }.to_json }
  let(:raw_response_json) { { "raw" => "response" }.to_json }

  before do
    # feature flag disabled by default
    allow(Flipper).to receive(:enabled?).with(:disable_ai_doc_screener).and_return(false)
    allow(BedrockDocScreener).to receive(:screen_document!).and_return([result_json, raw_response_json])
  end

  context "when disable_ai_doc_screener enabled" do
    before do
      allow(Flipper).to receive(:enabled?).with(:disable_ai_doc_screener).and_return(true)
    end

    it "does not call doc screener or create an assessment" do
      expect(BedrockDocScreener).not_to receive(:screen_document!)

      expect { described_class.perform_now(document_id) }.not_to change(DocAssessment, :count)
    end
  end

  context "when the document has no attachment" do
    let(:document) do
      create(:document).tap do |doc|
        doc.upload.purge
      end
    end

    it "returns early" do
      expect(BedrockDocScreener).not_to have_received(:screen_document!)
      expect { described_class.perform_now(document_id) }.not_to change(DocAssessment, :count)
    end
  end

  context "when there is no existing assessment" do
    it "creates an assessment, marks it processing, runs screener, then completes it" do
      expect do
        described_class.perform_now(document_id)
      end.to change(DocAssessment, :count).by(1)

      assessment = DocAssessment.last
      expect(assessment.document_id).to eq(document.id)
      expect(assessment.prompt_version).to eq(BedrockDocScreener::PROMPT_VERSION)
      expect(assessment.input_blob_id).to eq(document.upload.blob_id)
      expect(assessment.status).to eq("complete")
      expect(assessment.model_id).to eq(BedrockDocScreener::MODEL_ID)
      expect(assessment.result_json).to eq(result_json)
      expect(assessment.raw_response_json).to eq(raw_response_json)

      expect(BedrockDocScreener).to have_received(:screen_document!).with(document: document)
    end
  end

  context "when an existing assessment is not complete" do
    let!(:existing_assessment) do
      create(
        :doc_assessment,
        document: document,
        prompt_version: BedrockDocScreener::PROMPT_VERSION,
        input_blob_id: document.upload.blob_id,
        status: "failed",
        error: "error message here bla bla"
      )
    end

    it "reuses the existing assessment instead of creating a new one" do
      expect {
        described_class.perform_now(document_id)
      }.not_to change(DocAssessment, :count)

      expect(existing_assessment.reload.status).to eq("complete")
      expect(existing_assessment.model_id).to eq(BedrockDocScreener::MODEL_ID)
      expect(existing_assessment.error).to be_nil
      expect(existing_assessment.result_json).to eq(result_json)
      expect(existing_assessment.raw_response_json).to eq(raw_response_json)
    end
  end

  context "when an existing assessment is complete" do
    let!(:complete_assessment) do
      create(
        :doc_assessment,
        document: document,
        prompt_version: BedrockDocScreener::PROMPT_VERSION,
        input_blob_id: document.upload.blob_id,
        status: "complete",
        model_id: BedrockDocScreener::MODEL_ID,
        result_json: "{}",
        raw_response_json: "{}"
      )
    end

    it "creates a new assessment instead of reusing the complete one" do
      expect {
        described_class.perform_now(document_id)
      }.to change(DocAssessment, :count).by(1)

      new_assessment = DocAssessment.order(:created_at).last
      expect(new_assessment.id).not_to eq(complete_assessment.id)

      expect(new_assessment.status).to eq("complete")
      expect(new_assessment.document_id).to eq(document.id)
      expect(new_assessment.prompt_version).to eq(BedrockDocScreener::PROMPT_VERSION)
      expect(new_assessment.input_blob_id).to eq(document.upload.blob_id)
      expect(new_assessment.model_id).to eq(BedrockDocScreener::MODEL_ID)
      expect(new_assessment.result_json).to eq(result_json)
      expect(new_assessment.raw_response_json).to eq(raw_response_json)
    end
  end

  context "when the document is a text file" do
    let(:document) do
      create(:document).tap do |doc|
        doc.upload.attach(
          io: StringIO.new("Unusable file with unknown or unsupported file type."),
          filename: "invalid-attachment.txt",
          content_type: "text/plain;charset=UTF-8",
          identify: false
        )
      end
    end

    it "skips screening and does not create an assessment" do
      expect { described_class.perform_now(document_id) }.not_to change(DocAssessment, :count)
      expect(BedrockDocScreener).not_to have_received(:screen_document!)
    end
  end

  context "when the screener raises an error caused by the file" do
    [
      Aws::BedrockRuntime::Errors::ValidationException.new(nil, "Could not process image"),
      BedrockDocScreener::UnsupportedMediaTypeError.new("Unsupported media type: image/x-icon"),
      BedrockDocScreener::ImageTooLargeError.new("Image is still too large after resizing"),
      MiniMagick::Error.new("convert failed")
    ].each do |error|
      it "marks the assessment as failed without raising for #{error.class}" do
        allow(BedrockDocScreener).to receive(:screen_document!).and_raise(error)

        expect do
          expect { described_class.perform_now(document_id) }.not_to raise_error
        end.to change(DocAssessment, :count).by(1)

        assessment = DocAssessment.last
        expect(assessment.status).to eq("failed")
        expect(assessment.error).to eq("#{error.class}: #{error.message}")
      end
    end
  end

  context "when the screener raises an error" do
    let(:error) { StandardError.new("boom") }

    before do
      allow(BedrockDocScreener).to receive(:screen_document!).and_raise(error)
    end

    it "marks the assessment as failed and re-raises the error" do
      expect do
        expect { described_class.perform_now(document_id) }.to raise_error(StandardError, "boom")
      end.to change(DocAssessment, :count).by(1)

      assessment = DocAssessment.last
      expect(assessment.status).to eq("failed")
      expect(assessment.error).to include("StandardError: boom")
    end
  end

  describe "relabeling email and text message attachments" do
    include ActiveJob::TestHelper

    let(:show_smartscan_ui) { true }
    let(:site) { create(:site, show_smartscan_ui: show_smartscan_ui) }
    let(:client) { create(:client, vita_partner: site) }
    let(:document_type) { DocumentTypes::EmailAttachment.key }
    let(:document) { create(:document, client: client, document_type: document_type) }
    let(:suggested_document_type) { DocumentTypes::Form1099Int.key }
    let(:confidence) { 0.95 }
    let(:result_json) do
      {
        "matches_doc_type_verdict" => "fail",
        "suggested_document_type" => suggested_document_type,
        "document_quality_issues" => [],
        "explanation" => "This is a 1099-INT.",
        "confidence" => confidence
      }
    end

    before { clear_enqueued_jobs }

    it "changes the document type to the suggested type and rescreens it" do
      expect { described_class.perform_now(document_id) }.to have_enqueued_job(described_class).with(document_id)

      expect(document.reload.document_type).to eq(DocumentTypes::Form1099Int.key)
    end

    context "with a text message attachment" do
      let(:document_type) { DocumentTypes::TextMessageAttachment.key }

      it "changes the document type to the suggested type" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::Form1099Int.key)
      end
    end

    context "when Smart Scan is not confident" do
      let(:confidence) { 0.5 }

      it "keeps the attachment type" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::EmailAttachment.key)
      end
    end

    context "when Smart Scan does not suggest a type" do
      let(:suggested_document_type) { nil }

      it "keeps the attachment type" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::EmailAttachment.key)
      end
    end

    context "when Smart Scan suggests an attachment type" do
      let(:suggested_document_type) { DocumentTypes::TextMessageAttachment.key }

      it "keeps the original attachment type" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::EmailAttachment.key)
      end
    end

    context "when the suggested type is not valid for the document" do
      let(:suggested_document_type) { DocumentTypes::UnsignedForm8879.key }

      it "keeps the attachment type and completes the assessment" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::EmailAttachment.key)
        expect(DocAssessment.last.status).to eq("complete")
      end
    end

    context "when Smart Scan is off for the client's site" do
      let(:show_smartscan_ui) { false }

      it "keeps the attachment type" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::EmailAttachment.key)
      end
    end

    context "when the document is not an attachment" do
      let(:document_type) { DocumentTypes::Employment.key }

      it "does not change the document type" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::Employment.key)
      end
    end

    context "when the document was already scanned" do
      before do
        create(
          :doc_assessment,
          document: document,
          status: "complete",
          result_json: result_json
        )
      end

      it "does not overwrite a type a Hub user set" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::EmailAttachment.key)
      end
    end

    context "when the screener fails" do
      before do
        allow(BedrockDocScreener).to receive(:screen_document!).and_raise(BedrockDocScreener::UnsupportedMediaTypeError.new("nope"))
      end

      it "keeps the attachment type" do
        described_class.perform_now(document_id)

        expect(document.reload.document_type).to eq(DocumentTypes::EmailAttachment.key)
      end
    end
  end

  context "when Bedrock returns a response that can't be parsed" do
    let(:bedrock_response) { { "content" => [{ "type" => "text", "text" => "oops" }], "stop_reason" => "max_tokens" } }

    before do
      allow(BedrockDocScreener).to receive(:screen_document!).and_raise(
        BedrockDocScreener::InvalidResponseError.new("Bedrock response was cut off", raw_response_json: bedrock_response)
      )
    end

    it "marks the assessment as failed, keeps the raw response, and re-raises" do
      expect {
        described_class.perform_now(document_id)
      }.to raise_error(BedrockDocScreener::InvalidResponseError)

      assessment = DocAssessment.last
      expect(assessment.status).to eq("failed")
      expect(assessment.error).to include("cut off")
      expect(assessment.raw_response_json).to eq(bedrock_response)
    end
  end
end
