require "rails_helper"

RSpec.describe ConsentPagesController do
  render_views

  describe "#global_carryforward" do
    before do
      allow(Rails.configuration).to receive(:product_year).and_return(2027)
    end

    it "shows the consent expiration date in both places" do
      get :global_carryforward

      expect(response.body.scan("October 30, 2028").length).to eq 2
      expect(response.body).not_to include("November 30")
    end

    context "in spanish" do
      it "shows the consent expiration date in both places" do
        get :global_carryforward, params: { locale: "es" }

        expect(response.body.scan("30 de octubre de 2028").length).to eq 2
        expect(response.body).not_to include("noviembre")
      end
    end
  end
end
