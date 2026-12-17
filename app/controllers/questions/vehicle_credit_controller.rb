module Questions
  class VehicleCreditController < QuestionsController
    include AuthenticatedClientConcern
    include CompletesYesNoQuestionsConcern

    layout "yes_no_question"

    private

    def method_name
      "new_vehicle_purchased"
    end
  end
end
