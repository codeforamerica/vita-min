require "rails_helper"

describe MultiTenantService do
  context 'initialization' do
    context "when the service_type is not included on the list" do
      it "raises an argument error" do
        expect {
          described_class.new("something_random")
        }.to raise_error ArgumentError
      end
    end
  end

  describe "#url" do
    before do
      allow(Rails.configuration).to receive(:gyr_url).and_return "https://getyourrefund.org"
      allow(Rails.configuration).to receive(:statefile_url).and_return "https://fileyourstatetaxes.org"
    end

    it "creates a url based on the service name, locale, and passed path if any" do
      expect(described_class.new(:gyr).url(locale: "es")).to eq "https://getyourrefund.org/es"
      expect(described_class.new(:statefile).url(locale: "en")).to eq "https://fileyourstatetaxes.org/en"
    end
  end

  describe "#current_tax_year" do
    before do
      allow(Rails.application.config).to receive(:ctc_current_tax_year).and_return(2017)
      allow(Rails.application.config).to receive(:statefile_current_tax_year).and_return(2023)
    end

    it "returns the specific config values for each service" do
      expect(described_class.gyr.current_tax_year(Date.parse("4/7/2019"))).to eq 2018
      expect(described_class.statefile.current_tax_year).to eq 2023
    end
  end

  describe "#qualifying_relative_income_limit" do
    it "returns the configured limit for the current tax year, formatted as US currency" do
      allow_any_instance_of(described_class).to receive(:current_tax_year).and_return(2026)
      expect(described_class.gyr.qualifying_relative_income_limit).to eq "$5,300"
    end

    it "follows changes to the config setting" do
      allow_any_instance_of(described_class).to receive(:current_tax_year).and_return(2026)
      allow(Rails.application.config).to receive(:qualifying_relative_income_limit_by_tax_year).and_return({ 2026 => 9_999 })
      expect(described_class.gyr.qualifying_relative_income_limit).to eq "$9,999"
    end

    it "uses US formatting even when the locale is Spanish" do
      allow_any_instance_of(described_class).to receive(:current_tax_year).and_return(2026)
      I18n.with_locale(:es) do
        expect(described_class.gyr.qualifying_relative_income_limit).to eq "$5,300"
      end
    end

    it "has a limit configured for every GYR filing season" do
      missing = Rails.configuration.tax_year_filing_seasons.keys - Rails.configuration.qualifying_relative_income_limit_by_tax_year.keys
      expect(missing).to be_empty, "Add qualifying_relative_income_limit_by_tax_year entries for: #{missing.join(', ')}"
    end
  end

  describe "#filing_years" do
    before do
      allow(Rails.application.config).to receive(:ctc_current_tax_year).and_return(2023)
    end

    it "returns valid filing years for gyr when using DateTime.now" do
      fake_time = Rails.configuration.tax_year_filing_seasons[2020][1] + 3.years - 1.day
      # this is May 16, 2024 in which the deadline has passes and thus should show 3 years of filing
      Timecop.freeze(fake_time) do
        expect(described_class.new(:gyr).filing_years).to eq [2023, 2022, 2021]
      end
    end

    it "returns valid filing years for gyr when passed a time parameter that is past the deadline for a previous year" do
      fake_time = Rails.configuration.tax_year_filing_seasons[2020][1] + 3.years + 1.day

      expect(described_class.new(:gyr).filing_years(fake_time)).to eq [2023, 2022, 2021]
    end

    context "during the 2025 GYR open season" do
      it "returns 2021, 2022, 2023, 2024" do
        fake_time = DateTime.parse("2025-02-14")

        expect(described_class.new(:gyr).filing_years(fake_time)).to eq [2024, 2023, 2022, 2021]
      end
    end

    context "GYR 2025 after tax deadline but before end of login" do
      it "returns 2022, 2023, 2024" do
        fake_time = DateTime.parse("2025-06-23")

        expect(described_class.new(:gyr).filing_years(fake_time)).to eq [2024, 2023, 2022]
      end
    end

    context "GYR 2025 after end of login" do
      it "returns 2022, 2023, 2024 and 2025" do
        fake_time = DateTime.parse("2025-12-21")

        expect(described_class.new(:gyr).filing_years(fake_time)).to eq [2025, 2024, 2023, 2022]
      end
    end
  end

  describe "#hub_filing_years" do
    before do
      allow(Rails.application.config).to receive(:ctc_current_tax_year).and_return(2023)
    end

    context "during the 2025 GYR open season" do
      it "returns the same four years as #filing_years" do
        fake_time = DateTime.parse("2025-02-14")

        expect(described_class.new(:gyr).hub_filing_years(fake_time)).to eq [2024, 2023, 2022, 2021]
      end
    end

    context "GYR 2025 after the tax deadline" do
      it "keeps the oldest back tax year that #filing_years drops" do
        fake_time = DateTime.parse("2025-06-23")

        expect(described_class.new(:gyr).filing_years(fake_time)).to eq [2024, 2023, 2022]
        expect(described_class.new(:gyr).hub_filing_years(fake_time)).to eq [2024, 2023, 2022, 2021]
      end
    end

    context "once the next filing season has come into view" do
      it "drops the oldest back tax year along with the new current tax year" do
        fake_time = DateTime.parse("2025-12-21")

        expect(described_class.new(:gyr).hub_filing_years(fake_time)).to eq [2025, 2024, 2023, 2022]
      end
    end
  end

  describe "#between_deadline_and_end_of_in_progress_intake?" do
    before do
      allow(Rails.configuration).to receive(:tax_deadline).and_return(Date.new(2025, 4, 15))
      allow(Rails.configuration).to receive(:end_of_in_progress_intake).and_return(Date.new(2025, 10, 15))
    end

    it "returns true when the date is between deadline and end of in progress intake" do
      Timecop.freeze(Date.new(2025, 4, 20)) do
        expect(described_class.new(:gyr).between_deadline_and_end_of_in_progress_intake?).to eq true
      end
    end

    it "returns false when the date is not between deadline and end of in progress intake" do
      Timecop.freeze(Date.new(2025, 10, 20)) do
        expect(described_class.new(:gyr).between_deadline_and_end_of_in_progress_intake?).to eq false
      end
    end
  end



  describe "#backtax_years" do
    before do
      allow(Rails.application.config).to receive(:ctc_current_tax_year).and_return(2017)
      allow(MultiTenantService.gyr).to receive(:current_tax_year).and_return(2018)
    end

    around do |example|
      Timecop.freeze(DateTime.parse("2019-04-14 12:00:00")) do
        example.run
      end
    end

    it "returns 4 years for gyr" do
      expect(described_class.new(:gyr).backtax_years).to eq [2017, 2016, 2015]
    end
  end

  describe "#intake_model" do
    it "returns the correct model for the service" do
      expect(described_class.new(:gyr).intake_model).to eq Intake::GyrIntake
      expect {
        described_class.new(:statefile).intake_model
      }.to raise_error StandardError
    end
  end

  describe "#twilio_creds" do
    it "looks up credentials using upcased, service-specific env var names" do
      service_types = { gyr: "GYR", ctc: "CTC", statefile: "STATEFILE" }
      service_types.each do |service_type, upcased|
        expect(ENV).to receive(:[]).with("TWILIO_#{upcased}_ACCOUNT_SID").and_return("sid")
        expect(ENV).to receive(:[]).with("TWILIO_#{upcased}_AUTH_TOKEN").and_return("token")
        expect(ENV).to receive(:[]).with("TWILIO_#{upcased}_MESSAGING_SERVICE_SID").and_return("messaging_sid")

        creds = described_class.new(service_type).twilio_creds
        expect(creds).to eq(account_sid: "sid", auth_token: "token", messaging_service_sid: "messaging_sid")
      end
    end
  end

  describe "#twilio_status_webhook_url" do
    it "returns the twilio callback url except when statefile" do
      outgoing_message_id = create(:outgoing_text_message).id
      expect(described_class.new(:gyr).twilio_status_webhook_url(outgoing_message_id)).to eq twilio_update_status_url(outgoing_message_id, locale: nil)
      expect(described_class.new(:statefile).twilio_status_webhook_url(outgoing_message_id)).to be_nil
    end
  end
end
