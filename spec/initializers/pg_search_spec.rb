require "rails_helper"

RSpec.describe "pg_search bound search terms" do
  include SqlCaptureHelpers

  describe "Intake.search" do
    let!(:matching_intake) do
      create :intake, primary_first_name: "Zebediah", product_year: Rails.configuration.product_year
    end
    let!(:other_intake) do
      create :intake, primary_first_name: "Alfonso", product_year: Rails.configuration.product_year
    end

    before do
      Intake.update_all(needs_to_flush_searchable_data_set_at: 1.minute.ago)
      SearchIndexer.refresh_search_index
    end

    it "still finds matching records, including by prefix" do
      expect(Intake.search("Zebediah")).to contain_exactly(matching_intake)
      expect(Intake.search("zeb")).to contain_exactly(matching_intake)
    end

    it "requires every term to match" do
      expect(Intake.search("Zebediah Alfonso")).to be_empty
    end

    it "sends the search term as a bind parameter rather than in the SQL text" do
      statements = capture_sql { Intake.search("Zebediah").to_a }

      search = statements.find { |s| s[:sql].include?("to_tsquery") }
      expect(search[:sql]).not_to include("Zebediah")
      expect(search[:binds]).to include("Zebediah")
    end

    it "handles characters pg_search strips out" do
      expect { Intake.search("o'brien: test?").to_a }.not_to raise_error
    end
  end

  describe "User.search" do
    let!(:matching_user) { create :user, name: "Zebediah Example" }
    let!(:other_user) { create :user, name: "Alfonso Example" }

    it "still finds matching records" do
      expect(User.search("Zebediah")).to contain_exactly(matching_user)
    end

    it "sends the search term as a bind parameter rather than in the SQL text" do
      statements = capture_sql { User.search("Zebediah").to_a }

      search = statements.find { |s| s[:sql].include?("to_tsquery") }
      expect(search[:sql]).not_to include("Zebediah")
      expect(search[:binds]).to include("Zebediah")
    end
  end
end
