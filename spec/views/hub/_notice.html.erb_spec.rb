require "rails_helper"

describe "hub/_notice.html.erb" do
  it "renders the message with a decorative icon" do
    render partial: "hub/notice", locals: { message: "Smart Scan changed the status to Ready for review." }

    notice = Capybara.string(rendered).find(".hub-notice")
    expect(notice).to have_css(".hub-notice__body", text: "Smart Scan changed the status to Ready for review.")
    expect(notice).to have_css("img.hub-notice__icon[alt='']")
  end
end
