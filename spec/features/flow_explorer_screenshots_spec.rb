require "rails_helper"

RSpec.feature "Flow explorer screenshots for pages not covered by other flows", :flow_explorer_screenshot do
  scenario "reaching triage offboarding" do
    visit Questions::EligibilityWagesController.to_path_helper
    find("option[value='over_89000']").select_option
    check I18n.t("questions.eligibility_wages.edit.vita_income_ineligible.options.crypto")
    click_on I18n.t("general.continue")
    expect(page).to have_current_path(Questions::TriageOffboardingController.to_path_helper)
    FlowExplorerScreenshots.new.create_flow_explorer_screenshot
  end

  context "in the diy flow" do
    before do
      allow(Rails.configuration).to receive(:end_of_in_progress_intake).and_return(1.year.from_now)
    end

    scenario "going from qualifications to the email address page" do
      visit Diy::QualificationsController.to_path_helper
      expect(page).to have_current_path(Diy::QualificationsController.to_path_helper)
      FlowExplorerScreenshots.new.create_flow_explorer_screenshot

      visit Diy::FileYourselfController.to_path_helper
      click_on I18n.t("general.continue")
      expect(page).to have_current_path(Diy::DiyInitialInfoController.to_path_helper)
      FlowExplorerScreenshots.new.create_flow_explorer_screenshot

      fill_in I18n.t("diy.initial_info.edit.first_name"), with: "Gary"
      select "California", from: I18n.t("diy.initial_info.edit.state_of_residence")
      fill_in I18n.t("diy.initial_info.edit.zip_code"), with: "94110"
      click_on I18n.t("general.continue")
      expect(page).to have_current_path(Diy::DiyNotificationPreferenceController.to_path_helper)
      FlowExplorerScreenshots.new.create_flow_explorer_screenshot

      check I18n.t("views.questions.notification_preference.options.email_notification_opt_in")
      click_on I18n.t("general.continue")
      expect(page).to have_current_path(Diy::DiyEmailAddressController.to_path_helper)
      FlowExplorerScreenshots.new.create_flow_explorer_screenshot
    end
  end
end
