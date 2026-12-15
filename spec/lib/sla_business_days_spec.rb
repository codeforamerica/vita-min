require "rails_helper"

describe SLABusinessDays do
  # Presidents' Day: Monday, Feb 16, 2026
  describe ".before" do
    it "skips holidays as well as weekends" do
      tuesday_after_presidents_day = Time.utc(2026, 2, 17, 12)

      expect(described_class.before(1, tuesday_after_presidents_day)).to eq Time.utc(2026, 2, 13, 12)
    end

    it "matches plain business_time when there is no holiday in the window" do
      wednesday = Time.utc(2026, 3, 11, 12)

      expect(described_class.before(6, wednesday)).to eq 6.business_days.before(wednesday)
    end

    it "skips a weekend holiday's observed weekday" do
      # Christmas 2027 is a Saturday; it is observed Friday, Dec 24
      monday = Time.utc(2027, 12, 27, 12)

      expect(described_class.before(1, monday)).to eq Time.utc(2027, 12, 23, 12)
    end

    it "defaults to the current time" do
      Timecop.freeze(Time.utc(2026, 2, 17, 12)) do
        expect(described_class.before(1)).to eq Time.utc(2026, 2, 13, 12)
      end
    end
  end

  describe ".between" do
    it "does not count holidays" do
      expect(described_class.between(Time.utc(2026, 2, 13, 12), Time.utc(2026, 2, 17, 12))).to eq 1
    end

    it "handles ranges that cross New Year's" do
      # Dec 30, Dec 31 count; Jan 1, 2027 (Friday) is a holiday
      expect(described_class.between(Time.utc(2026, 12, 30, 12), Time.utc(2027, 1, 4, 12))).to eq 2
    end
  end

  describe ".breach_threshold / .approaching_range / .recently_contacted_threshold" do
    let(:tuesday_week_after_presidents_day) { Time.utc(2026, 2, 24, 12) }

    it "uses 6 business days for breach" do
      expect(described_class.breach_threshold(tuesday_week_after_presidents_day)).to eq Time.utc(2026, 2, 13, 12)
    end

    it "uses 4 to 6 business days for approaching" do
      expect(described_class.approaching_range(tuesday_week_after_presidents_day))
        .to eq Time.utc(2026, 2, 13, 12)..Time.utc(2026, 2, 18, 12)
    end

    it "uses 1 business day for recently contacted" do
      expect(described_class.recently_contacted_threshold(Time.utc(2026, 2, 17, 12))).to eq Time.utc(2026, 2, 13, 12)
    end
  end

  describe "global business_time config" do
    it "is not changed, so other business_days callers keep weekends-only behavior" do
      described_class.before(1, Time.utc(2026, 2, 17, 12))

      expect(BusinessTime::Config.holidays).to be_empty
      expect(1.business_days.before(Time.utc(2026, 2, 17, 12))).to eq Time.utc(2026, 2, 16, 12)
    end
  end

  context "pending Product decisions" do
    it "skips Columbus / Indigenous Peoples' Day (Mon Oct 12, 2026)" do
      pending "Product to confirm whether Columbus Day counts (it is in :federalreservebanks, not :us)"

      expect(described_class.between(Time.utc(2026, 10, 9, 12), Time.utc(2026, 10, 13, 12))).to eq 1
    end

    it "skips Independence Day observed on Friday, Jul 3, 2026" do
      pending "Product to confirm; the holidays gem does not shift Jul 4 when it falls on a weekend"

      expect(described_class.between(Time.utc(2026, 7, 2, 12), Time.utc(2026, 7, 6, 12))).to eq 1
    end
  end
end
