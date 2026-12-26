require "rails_helper"

RSpec.describe SearchIndexer do
  include SqlCaptureHelpers

  describe ".refresh_filterable_properties" do
    let(:client) { create :client, needs_to_flush_filterable_properties_set_at: 1.minute.ago }
    let!(:intake) { create :intake, client: client, product_year: Rails.configuration.product_year }
    let!(:tax_return) { create :gyr_tax_return, :intake_ready, client: client }

    before do
      client.update_columns(
        filterable_tax_return_properties: nil,
        filterable_product_year: nil,
        needs_to_flush_filterable_properties_set_at: 1.minute.ago
      )
    end

    it "updates the client's filterable properties" do
      described_class.refresh_filterable_properties([client.id])

      client.reload
      expect(client.filterable_product_year).to eq(Rails.configuration.product_year)
      expect(client.filterable_tax_return_properties).to contain_exactly(
        hash_including("year" => tax_return.year, "current_state" => "intake_ready", "service_type" => tax_return.service_type)
      )
      expect(client.filterable_number_of_required_documents).to eq(client.number_of_required_documents)
      expect(client.needs_to_flush_filterable_properties_set_at).to be_nil
    end

    it "sends the values as a bind parameter rather than in the SQL text" do
      statements = capture_sql { described_class.refresh_filterable_properties([client.id]) }

      update = statements.find { |s| s[:sql].match?(/UPDATE clients SET/i) }
      expect(update).to be_present
      expect(update[:sql]).to include("$1")
      expect(update[:sql]).not_to include("intake_ready")
      expect(update[:binds].join).to include("intake_ready")
    end

    context "when the client is in the returning client experiment's skip_identity_documents arm with no income documents" do
      before do
        ExperimentService.ensure_experiments_exist_in_database
        experiment = Experiment.find_by(key: ExperimentService::RETURNING_CLIENT_EXPERIMENT)
        experiment.update!(enabled: true)
        create :experiment_participant, experiment: experiment, treatment: "skip_identity_documents", record: intake
      end

      it "stores 0% uploaded instead of NaN or NULL" do
        expect(client.number_of_required_documents).to eq(0)

        described_class.refresh_filterable_properties([client.id])

        client.reload
        expect(client.filterable_number_of_required_documents).to eq(0)
        expect(client.filterable_percentage_of_required_documents_uploaded).to eq(0)
      end
    end

    it "accepts a relation of clients" do
      described_class.refresh_filterable_properties(Client.where(id: client.id))

      expect(client.reload.filterable_product_year).to eq(Rails.configuration.product_year)
    end

    it "does nothing when there are no clients to refresh" do
      expect { described_class.refresh_filterable_properties([]) }.not_to raise_error
    end
  end

  describe ".refresh_search_index" do
    let(:client) { create :client }
    let!(:intake) do
      create :intake, client: client, primary_first_name: "Zebediah", product_year: Rails.configuration.product_year
    end

    before { intake.update_columns(searchable_data: nil, needs_to_flush_searchable_data_set_at: 1.minute.ago) }

    it "rebuilds the search data and clears the flush marker" do
      described_class.refresh_search_index

      intake.reload
      expect(intake.searchable_data).to include("zebediah")
      expect(intake.needs_to_flush_searchable_data_set_at).to be_nil
    end

    it "sends the IDs and cutoff as bind parameters rather than in the SQL text" do
      statements = capture_sql { described_class.refresh_search_index }

      update = statements.find { |s| s[:sql].match?(/UPDATE intakes SET/i) }
      expect(update).to be_present
      expect(update[:sql]).to include("$1").and include("$2")
      expect(update[:sql]).not_to include("{#{intake.id}")
    end

    it "leaves intakes that aren't marked for flushing alone" do
      intake.update_columns(needs_to_flush_searchable_data_set_at: nil)

      expect { described_class.refresh_search_index }.not_to(change { intake.reload.searchable_data })
    end
  end
end
