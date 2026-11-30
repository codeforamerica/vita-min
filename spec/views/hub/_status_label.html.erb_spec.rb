require "rails_helper"

describe "hub/_status_label.html.erb" do
  it "renders Pass without an icon" do
    render partial: "hub/status_label", locals: { status: :pass }

    label = Capybara.string(rendered).find(".hub-status-label--pass")
    expect(label).to have_text("Pass")
    expect(label).not_to have_css("img")
  end

  it "renders Needs review with a decorative info icon" do
    render partial: "hub/status_label", locals: { status: :needs_review }

    label = Capybara.string(rendered).find(".hub-status-label--needs-review")
    expect(label).to have_text("Needs review")
    expect(label).to have_css("img.hub-status-label__icon[alt='']")
  end

  it "renders Missing with a decorative info icon" do
    render partial: "hub/status_label", locals: { status: :missing }

    label = Capybara.string(rendered).find(".hub-status-label--missing")
    expect(label).to have_text("Missing")
    expect(label).to have_css("img.hub-status-label__icon[alt='']")
  end

  it "raises for an unknown status" do
    expect {
      render partial: "hub/status_label", locals: { status: :unknown }
    }.to raise_error(ActionView::Template::Error, /key not found: :unknown/)
  end
end
