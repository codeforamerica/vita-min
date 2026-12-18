module Questions
  class VehicleCreditController < QuestionsController
    include AuthenticatedClientConcern

    layout "yes_no_question"

    def self.show?(intake)
      intake.most_recent_filing_year >= 2025
    end

    private

    def method_name
      "new_vehicle_purchased"
    end
  end
end