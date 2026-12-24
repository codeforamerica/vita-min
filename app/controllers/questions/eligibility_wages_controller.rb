module Questions
  class EligibilityWagesController < PersonalInfoController
    before_action :redirect_if_matching_source_param
    before_action :redirect_if_completed_intake_present

    def self.show?(_intake)
      true
    end

    # Reached before a product (Assist/FileMyself) is chosen, so it keeps the platform
    # header rather than Questions::QuestionsController's "assist" default. Note:
    # PersonalInfoController itself (this class's parent) is also used later in the
    # flow as the main "contact info" step, after a product has been chosen, so
    # added override here instead of on the shared parent class.
    def header_variation
      "platform"
    end

    def redirect_if_matching_source_param
      redirect_to_intake_after_triage if SourceParameter.source_skips_triage(session[:source])
    end

    def next_path
      if current_intake.triage_income_level_over_95000? && current_intake.triage_vita_income_ineligible_yes?
        Questions::TriageOffboardingController.to_path_helper
      else
        super
      end
    end

    def redirect_if_completed_intake_present
      if current_intake && current_intake.completed_at.present?
        redirect_to portal_root_path
      end
    end
  end
end
