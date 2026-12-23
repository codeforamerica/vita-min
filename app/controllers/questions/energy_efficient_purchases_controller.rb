module Questions
  class EnergyEfficientPurchasesController < QuestionsController
    include AuthenticatedClientConcern

    before_action :redirect_unless_shown, only: :edit

    layout "yes_no_question"

    def self.show?(intake)
      intake.energy_efficient_purchases_year.present?
    end

    private

    def method_name
      "bought_energy_efficient_items"
    end

    def redirect_unless_shown
      redirect_to next_path unless self.class.show?(current_intake)
    end
  end
end
