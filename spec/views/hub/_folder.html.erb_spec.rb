require "rails_helper"

describe "hub/_folder.html.erb" do
  it "renders a closed folder with the title in the summary and the block as its contents" do
    render layout: "hub/folder", locals: { title: "2026" } do
      "Folder contents"
    end

    folder = Capybara.string(rendered).find("details.hub-folder")
    expect(folder[:open]).to be_nil
    expect(folder).to have_css("summary .hub-folder__title", text: "2026")
    expect(folder).to have_css(".hub-folder__body", text: "Folder contents", visible: :all)
  end

  it "starts open when open is true" do
    render layout: "hub/folder", locals: { title: "2026", open: true } do
      "Folder contents"
    end

    expect(Capybara.string(rendered)).to have_css("details.hub-folder[open]")
  end

  it "renders header content next to the title" do
    render layout: "hub/folder", locals: { title: "2026", header: "1 document needs your review" } do
      "Folder contents"
    end

    expect(Capybara.string(rendered)).to have_css("summary", text: "1 document needs your review")
  end
end
