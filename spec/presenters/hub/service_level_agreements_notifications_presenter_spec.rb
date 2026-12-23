require "rails_helper"

describe Hub::Dashboard::ServiceLevelAgreementsNotificationsPresenter do
  subject { described_class.new(clients, selected_orgs_and_sites) }

  let(:coalition) { create :coalition }
  let(:oregano_org) { create :organization, name: "Oregano Org", coalition: coalition }
  let(:orangutan_organization) { create :organization, name: "Orangutan Organization", coalition: coalition }
  let(:selected_orgs_and_sites) { [oregano_org, orangutan_organization] }
  let(:clients) { Client.all }

  before do
    create :client, vita_partner: oregano_org, last_outgoing_communication_at: SLABusinessDays.before(5), intake: (build :intake), tax_returns: [build(:gyr_tax_return, :prep_ready_for_prep)]
    create :client, vita_partner: oregano_org, last_outgoing_communication_at: SLABusinessDays.before(7), intake: (build :intake), tax_returns: [build(:gyr_tax_return, :prep_ready_for_prep)]
    create :client, vita_partner: orangutan_organization, last_outgoing_communication_at: SLABusinessDays.before(5), intake: (build :intake), tax_returns: [build(:gyr_tax_return, :prep_ready_for_prep)]
    create :client, vita_partner: orangutan_organization, last_outgoing_communication_at: SLABusinessDays.before(8), intake: (build :intake), tax_returns: [build(:gyr_tax_return, :prep_ready_for_prep)]
    create :client, vita_partner: orangutan_organization, last_outgoing_communication_at: SLABusinessDays.before(9), intake: (build :intake), tax_returns: [build(:gyr_tax_return, :prep_ready_for_prep)]
  end

  describe "#approaching_sla_clients" do
    it "returns clients whose last communication was between 4 and 6 business days ago, and have active returns" do
      expect(subject.approaching_sla_clients_count).to eq 2
    end
  end

  describe "#breached_sla_clients" do
    it "returns clients whose last communication was more than 6 business days ago and have active returns" do
      expect(subject.breached_sla_clients_count).to eq 3
    end
  end

  context "when a holiday falls within the SLA window" do
    # Tuesday the week after Presidents' Day (Mon Feb 16, 2026)
    around do |example|
      Timecop.freeze(Time.utc(2026, 2, 24, 12)) { example.run }
    end

    before do
      # 6 weekdays ago, but only 5 business days ago because of the holiday
      create :client, vita_partner: oregano_org, last_outgoing_communication_at: Time.utc(2026, 2, 13, 13), intake: (build :intake), tax_returns: [build(:gyr_tax_return, :prep_ready_for_prep)]
    end

    it "counts the client as approaching, not breached" do
      expect(subject.approaching_sla_clients_count).to eq 3
      expect(subject.breached_sla_clients_count).to eq 3
    end
  end

  describe "#approaching_sla_client_ids" do
    it "returns the ids of organizations with approaching SLA clients" do
      expect(subject.approaching_sla_client_ids).to contain_exactly(oregano_org.id, orangutan_organization.id)
    end
  end

  describe "#breached_sla_client_ids" do
    it "returns the ids of organizations with breached SLA clients" do
      expect(subject.breached_sla_client_ids).to contain_exactly(oregano_org.id, orangutan_organization.id)
    end
  end
end
