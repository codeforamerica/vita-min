module Questions
  class EligibilityHouseholdController < QuestionsController
    include AnonymousIntakeConcern

    layout "intake"

    # Reached before a product (Assist/FileMyself) is chosen, so it keeps the platform
    # header rather than Questions::QuestionsController's "assist" default.
    def header_variation
      "platform"
    end

    def next_path
      TriageResultService.new(current_intake).after_household_triaged_route || super
    end

    private

    def allow_other_host_redirect?
      true
    end
  end
end