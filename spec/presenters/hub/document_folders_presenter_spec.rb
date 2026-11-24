require "rails_helper"

RSpec.describe Hub::DocumentFoldersPresenter do
  let(:client) { create :client, intake: build(:intake) }
  let!(:tax_return_2026) { create :tax_return, client: client, year: 2026 }
  let!(:tax_return_2025) { create :tax_return, client: client, year: 2025 }
  let(:include_needs_review) { true }
  let(:required_document_counts) { {} }
  let(:presenter) do
    described_class.new(
      client: client,
      documents: client.documents.active.includes(:tax_return, :assessments).to_a,
      include_needs_review: include_needs_review
    )
  end

  before do
    allow(client).to receive(:required_document_counts).and_return(required_document_counts)
  end

  def folder_for(year)
    presenter.year_folders.find { |folder| folder.year == year }
  end

  describe "#general_folder" do
    let!(:general_document) { create :document, client: client, tax_return: nil }
    let!(:year_document) { create :document, client: client, tax_return: tax_return_2026 }

    it "holds documents without a tax return and never alerts" do
      folder = presenter.general_folder

      expect(folder.documents).to eq [general_document]
      expect(folder).to be_general
      expect(folder).not_to be_alert
    end
  end

  describe "#year_folders" do
    it "returns one folder per tax year, most recent first" do
      expect(presenter.year_folders.map(&:year)).to eq [2026, 2025]
    end

    context "when nothing needs review and nothing is missing" do
      let!(:document) { create :document, client: client, tax_return: tax_return_2026 }

      before { create :doc_assessment, document: document, result_json: { "matches_doc_type_verdict" => "pass" } }

      it "does not alert" do
        expect(folder_for(2026)).not_to be_alert
        expect(folder_for(2025)).not_to be_alert
      end
    end

    context "with documents whose latest Smart Scan needs review" do
      let!(:needs_review_document) { create :document, client: client, tax_return: tax_return_2026 }
      let!(:reviewed_document) { create :document, client: client, tax_return: tax_return_2026 }
      let!(:other_year_document) { create :document, client: client, tax_return: tax_return_2025 }

      before do
        create :doc_assessment, document: needs_review_document, created_at: 2.days.ago, result_json: { "matches_doc_type_verdict" => "pass" }
        create :doc_assessment, document: needs_review_document, created_at: 1.day.ago
        create :doc_assessment, document: reviewed_document, created_at: 2.days.ago
        create :doc_assessment, document: reviewed_document, created_at: 1.day.ago, result_json: { "matches_doc_type_verdict" => "pass" }
        create :doc_assessment, document: other_year_document, result_json: { "matches_doc_type_verdict" => "fail" }
      end

      it "counts them in their tax year's folder" do
        expect(folder_for(2026).needs_review_count).to eq 1
        expect(folder_for(2026)).to be_alert
        expect(folder_for(2025).needs_review_count).to eq 0
      end

      context "when the user cannot see Smart Scan results" do
        let(:include_needs_review) { false }

        it "does not count them" do
          expect(folder_for(2026).needs_review_count).to eq 0
          expect(folder_for(2026)).not_to be_alert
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

      it "counts them in the most recent filing year's folder only" do
        expect(folder_for(2026).missing_count).to eq 2
        expect(folder_for(2026)).to be_alert
        expect(folder_for(2025).missing_count).to eq 0
      end

      context "when the client has no tax return for the most recent filing year" do
        before do
          tax_return_2026.destroy
          tax_return_2025.destroy
          allow(client.intake).to receive(:most_recent_filing_year).and_return(2026)
        end

        it "still shows a folder for that year" do
          expect(presenter.year_folders.map(&:year)).to eq [2026]
          expect(folder_for(2026).missing_count).to eq 2
        end
      end
    end
  end
end
