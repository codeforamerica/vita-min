require "rails_helper"

RSpec.describe Hub::DocumentFolderAlertsPresenter do
  let(:client) { create :client, intake: build(:intake) }
  let(:tax_return) { create :tax_return, client: client, year: 2026 }
  let(:include_needs_review) { true }
  let(:required_document_counts) { {} }
  let(:presenter) { described_class.new(client: client, include_needs_review: include_needs_review) }

  before do
    allow(client).to receive(:required_document_counts).and_return(required_document_counts)
    allow(client.intake).to receive(:most_recent_filing_year).and_return(2026)
  end

  describe "#for_year" do
    context "with documents whose latest Smart Scan needs review" do
      let!(:needs_review_document) { create :document, client: client, tax_return: tax_return }
      let!(:passed_document) { create :document, client: client, tax_return: tax_return }
      let!(:unscanned_document) { create :document, client: client, tax_return: tax_return }
      let(:documents) { client.documents.includes(:latest_assessment).to_a }

      before do
        create :doc_assessment, :pass, document: needs_review_document, created_at: 2.days.ago
        create :doc_assessment, :fail, document: needs_review_document, created_at: 1.day.ago
        create :doc_assessment, :fail, document: passed_document, created_at: 2.days.ago
        create :doc_assessment, :pass, document: passed_document, created_at: 1.day.ago
        create :doc_assessment, :processing, document: unscanned_document
      end

      it "counts them" do
        alert = presenter.for_year(2026, documents)

        expect(alert.needs_review_count).to eq 1
        expect(alert).to be_present
      end

      context "when the user cannot see Smart Scan results" do
        let(:include_needs_review) { false }

        it "does not count them" do
          alert = presenter.for_year(2026, documents)

          expect(alert.needs_review_count).to eq 0
          expect(alert).not_to be_present
        end
      end
    end

    context "with missing required documents" do
      let(:required_document_counts) do
        {
          "Form1098" => { required_count: 1, provided_count: 0, clamped_provided_count: 0 },
          "W2" => { required_count: 2, provided_count: 3, clamped_provided_count: 2 },
          "Identity" => { required_count: 2, provided_count: 1, clamped_provided_count: 1 }
        }
      end

      it "counts them only for the most recent filing year" do
        expect(presenter.for_year(2026, []).missing_count).to eq 2
        expect(presenter.for_year(2025, []).missing_count).to eq 0
      end
    end
  end

  describe "#missing_documents_year" do
    context "when nothing is missing" do
      it "is nil" do
        expect(presenter.missing_documents_year).to be_nil
      end
    end

    context "when documents are missing" do
      let(:required_document_counts) do
        { "Form1098" => { required_count: 1, provided_count: 0, clamped_provided_count: 0 } }
      end

      it "is the most recent filing year" do
        expect(presenter.missing_documents_year).to eq 2026
      end
    end
  end
end
