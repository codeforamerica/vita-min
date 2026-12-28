module Questions
  class EligibilityStateController < QuestionsController
    include AnonymousIntakeConcern

    layout "intake"

    # Reached before a product (Assist/FileMyself) is chosen, so it keeps the platform
    # header rather than Questions::QuestionsController's "assist" default.
    def header_variation
      "platform"
    end
  end
end
