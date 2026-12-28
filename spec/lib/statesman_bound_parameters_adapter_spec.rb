require "rails_helper"

RSpec.describe StatesmanBoundParametersAdapter do
  include SqlCaptureHelpers

  let(:tax_return) { create :gyr_tax_return, :intake_ready }

  it "is the configured Statesman storage adapter" do
    expect(Statesman.storage_adapter).to eq(described_class)
  end

  it "keeps exactly one most_recent transition per tax return" do
    tax_return.transition_to!("prep_ready_for_prep")
    tax_return.transition_to!("prep_preparing")

    transitions = tax_return.tax_return_transitions.reload
    expect(transitions.select(&:most_recent).map(&:to_state)).to eq(["prep_preparing"])
    expect(tax_return.current_state).to eq("prep_preparing")
  end

  it "sends the parent ID and timestamp as bind parameters rather than in the SQL text" do
    statements = capture_sql { tax_return.transition_to!("prep_ready_for_prep") }

    update = statements.find { |s| s[:sql].include?('UPDATE "tax_return_transitions"') }
    expect(update).to be_present
    expect(update[:sql]).to include("$1").and include("$2")
    expect(update[:sql]).not_to match(/= #{tax_return.id}\b/)
    expect(update[:binds]).to include(tax_return.id)
  end
end
