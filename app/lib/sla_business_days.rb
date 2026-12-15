# Business-day math for Hub SLA tracking (approaching / breached SLA, "last contact" counts).
#
# Skips weekends AND holidays. Holidays are applied only inside these calls via a thread-local
# BusinessTime::Config override, so other `N.business_days` usages in the app (e.g. state file
# payment deadlines) keep their current weekends-only behavior.
class SLABusinessDays
  # Arguments for Holidays.between. :observed shifts weekend holidays to the nearest weekday
  # (except Independence Day, which the holidays gem does not shift).
  HOLIDAY_REGIONS = [:us, :observed].freeze

  RECENTLY_CONTACTED_DAYS = 1
  APPROACHING_DAYS = 4
  BREACH_DAYS = 6

  class << self
    # The time `days` business days before `time`.
    def before(days, time = Time.current)
      with_holidays(time.year, time.year) { days.business_days.before(time) }
    end

    # Whole business days between the UTC dates of two times.
    def between(from_time, to_time = Time.current)
      from_date = from_time.utc.to_date
      to_date = to_time.utc.to_date
      with_holidays(from_date.year, to_date.year) { from_date.business_days_until(to_date) }
    end

    def recently_contacted_threshold(time = Time.current)
      before(RECENTLY_CONTACTED_DAYS, time)
    end

    def approaching_range(time = Time.current)
      before(BREACH_DAYS, time)..before(APPROACHING_DAYS, time)
    end

    def breach_threshold(time = Time.current)
      before(BREACH_DAYS, time)
    end

    # Holiday dates from the year before `first_year` through the year after `last_year`,
    # so lookbacks that cross New Year's are covered.
    def holidays(first_year, last_year)
      cache.compute_if_absent([first_year, last_year]) do
        Holidays.between(Date.new(first_year - 1, 1, 1), Date.new(last_year + 1, 12, 31), *HOLIDAY_REGIONS)
                .map { |holiday| holiday[:date] }
                .to_set
                .freeze
      end
    end

    private

    def with_holidays(first_year, last_year, &block)
      BusinessTime::Config.with(holidays: holidays(first_year, last_year), &block)
    end

    def cache
      @cache ||= Concurrent::Map.new
    end
  end
end
