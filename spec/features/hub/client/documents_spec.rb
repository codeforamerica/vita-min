require "rails_helper"
require 'mini_magick'

RSpec.feature "View and edit documents for a client" do
  context "As an authenticated (non-admin) user" do
    let(:user) { create :organization_lead_user, name: "Org Lead" }
    let(:client) { create :client, vita_partner: user.role.organization, intake: build(:intake, preferred_name: "Bart Simpson") }
    let(:tax_return_1) { create :tax_return, client: client, year: 2019 }
    let!(:document_1) { create :document, display_name: "ID.jpg", client: client, intake: client.intake, tax_return: tax_return_1, document_type: "Care Provider Statement", uploaded_by: client }
    let!(:document_2) { create :document, display_name: "W-2.pdf", client: client, intake: client.intake, tax_return: tax_return_1, document_type: "Care Provider Statement" }
    let!(:document_3) { create :document, display_name: "consent.pdf", client: client, intake: client.intake, uploaded_by: nil }
    let!(:assessment_pass) { create(:doc_assessment, :pass, document: document_1) }
    let!(:assessment_fail) { create(:doc_assessment, :fail, document: document_2) }
    let!(:assessment_attention) { create(:doc_assessment, :attention, document: document_3) }

    before do
      login_as user
      create :tax_return, client: client, year: 2017
      allow(BedrockDocScreener).to receive(:screen_document!).and_return([{}, {}])
    end

    def image_dimensions(document)
      document.upload.open do |tempfile|
        image = MiniMagick::Image.open(tempfile.path)
        { width: image.width, height: image.height }
      end
    end

    scenario "view document list and edit document attributes" do
      page.driver.header("User-Agent", "GeckoFox")

      visit hub_client_documents_path(client_id: client.id)

      expect(page).to have_selector("h1", text: "Bart Simpson")
      expect(page).to have_selector("#document-#{document_1.id}", text: "ID.jpg")
      expect(page).to have_selector("#document-#{document_1.id}", text: "Care Provider Statement")
      expect(page).to have_selector("#document-#{document_1.id} .document-column__uploaded-by", text: "Bart Simpson")
      expect(page).to have_selector("#document-#{document_3.id} .document-column__uploaded-by", text: "Auto-generated")
      expect(page).not_to have_selector("th", text: "Tax return")

      within "#document-#{document_1.id}" do
        click_on "Edit"
      end

      expect(page).to have_text("Edit Document")

      fill_in("Display name", with: "Updated Document Title")
      select("2017", from: "Tax return")
      select("Secondary ID", from: "Document type")

      click_on "Save"

      expect(page).to have_selector("h1", text: "Bart Simpson")
      expect(page).to have_selector("#document-#{document_1.id}", text: "Updated Document Title")
      expect(document_1.reload.tax_return.year).to eq 2017
      expect(page).to have_selector("#document-#{document_1.id}", text: "Secondary ID")

      # Smart Scan column should be hidden for non-admin users.
      expect(page).to_not have_text('Smart Scan')
      [document_1, document_2, document_3].each do |document|
        within "#document-#{document.id}" do
          expect(page).not_to have_selector(".label--status")
        end
      end
    end

    scenario "can rotate a document", js: true do
      visit hub_client_documents_path(client_id: client.id)

      expect(page).to have_selector("h1", text: "Bart Simpson")
      expect(page).to have_selector("#document-#{document_1.id}", text: "ID.jpg")

      within "#document-#{document_1.id}" do
        click_on "Edit"
      end

      original_dimensions = image_dimensions(document_1)

      expect(page).to have_text("Edit Document")

      click_on "Rotate Image"

      click_on "Save"

      retries = 10
      until enqueued_jobs_with.count == 0 || retries == 0 do
        puts "Waiting for #{enqueued_jobs_with.count} jobs to complete"
        perform_enqueued_jobs
        retries = retries - 1
        sleep(0.5)
      end

      new_dimensions = image_dimensions(document_1.reload)

      expect(original_dimensions[:height]).not_to eq(new_dimensions[:height])
    end

    scenario 'cannot see smartscan card on Edit page' do
      visit hub_client_documents_path(client_id: client.id)
      within "#document-#{document_1.id}" do
        click_on 'Edit'
      end
      expect(page).to_not have_text('Smart Scan Notes')
    end

    scenario "uploading a document to a client's documents page" do
      original_document_count = client.documents.count

      visit hub_client_documents_path(client_id: client.id)

      click_on "Add document"

      attach_file "document_upload", Rails.root.join("spec", "fixtures", "files", "document_bundle.pdf")

      fill_in "Display name", with: "A new final document"

      select "Final Tax Document", from: "Document type"
      select "2017", from: "Tax return"

      click_on "Save"
      expect(client.documents.count).to eq original_document_count + 1

      expect(page).to have_text("Confirm Final Tax Document")
      click_on "No"

      # deletes the original document and renders new
      expect(client.documents.count).to eq original_document_count + 0

      expect(page).to have_select("Document type", selected: "Final Tax Document")
      expect(page).to have_select("Tax return", selected: "2017")
      expect(page).to have_field("Display name", with: "A new final document")
      attach_file "document_upload", Rails.root.join("spec", "fixtures", "files", "document_bundle.pdf")

      click_on "Save"

      expect(page).to have_text("Confirm Final Tax Document")
      click_on "Yes"

      within "#document-#{Document.last.id}" do
        expect(page).to have_content("Final Tax Document")
        expect(page).to have_selector(".document-column__uploaded-by", text: "Org Lead")
      end
      expect(Document.last.tax_return.year).to eq 2017
      expect(client.documents.count).to eq original_document_count + 1
    end

    scenario "trying to upload a corrupt document to a client's documents page" do
      visit hub_client_documents_path(client_id: client.id)

      click_on "Add document"

      attach_file "document_upload", Rails.root.join("spec", "fixtures", "files", "corrupted.pdf")
      fill_in "Display name", with: "A 8879"

      select "Form 8879 (Unsigned)", from: "Document type"
      select "2017", from: "Tax return"

      click_on "Save"

      expect(page).to have_text("File is corrupt. Please generate a new PDF and try uploading again.")
    end
  end

  context 'as an authenticated team members who have role with a site' do
    let(:organization) { create :organization }
    let(:site_1) { create(:site, parent_organization: organization, show_smartscan_ui: true) }
    let(:user_1) {create :team_member_user, name: "Team Member Gertrude", role: create(:team_member_role, sites: [site_1]) }
    let(:client_1) { create :client, vita_partner: site_1, intake: build(:intake, preferred_name: "Lisa Simpson") }
    let(:tax_return_1) { create :tax_return, client: client_1, year: 2019 }
    let!(:document_1) { create :document, display_name: "ID.jpg", client: client_1, intake: client_1.intake, tax_return: tax_return_1, document_type: "Care Provider Statement", uploaded_by: client_1 }

    let(:site_2) { create(:site, parent_organization: organization, show_smartscan_ui: false) }
    let(:user_2) { create :team_member_user, name: "Team Member Finnegan", role: create(:team_member_role, sites: [site_2]) }
    let(:client_2) { create :client, vita_partner: site_2, intake: build(:intake, preferred_name: "Broccoli Bob") }
    let!(:document_2) { create :document, display_name: "ID.jpg", client: client_2, intake: client_2.intake, tax_return: tax_return_2, document_type: "Care Provider Statement", uploaded_by: client_2 }
    let(:tax_return_2) { create :tax_return, client: client_2, year: 2019 }

    scenario "Smart Scan feature is visible for user 1 at site 1 (smart scan enabled for this site)" do
      login_as user_1
      assessment = create(:doc_assessment, :pass, document: document_1)

      visit hub_client_documents_path(client_id: client_1.id)
      within "#document-#{document_1.id}" do
        expect(page).to have_selector('[data-status="pass"]')
      end

      visit edit_hub_client_document_path(client_id: client_1.id, id: document_1.id)
      expect(page).to have_text("Smart Scan Notes")
      expect(page).to have_text("Is the Smart Scan label correct?")
      find('img[alt="correct"]').ancestor("button").click
      expect(DocAssessmentFeedback.last).to have_attributes(doc_assessment: assessment, user: user_1, feedback: "correct")

      expect(page).to have_text("Smart Scan Notes")
      # feedback box disappears once feedback is given
      expect(page).not_to have_text("Is the Smart Scan label correct?")
    end

    scenario "Smart Scan feature is not visible for user 2 at site 2 (smart scan disabled for this site)" do
      login_as user_2
      create(:doc_assessment, :pass, document: document_2)

      visit hub_client_documents_path(client_id: client_2.id)
      within "#document-#{document_2.id}" do
        expect(page).to_not have_selector('[data-status="pass"]')
      end
    end
  end

  context "As an authenticated admin user" do
    let(:user) { create :admin_user, name: "Admin User 1138" }
    let(:client) { create :client, intake: build(:intake, preferred_name: "Bart Simpson") }
    let(:tax_return_1) { create :tax_return, client: client, year: 2019 }
    let!(:document_1) { create :document, display_name: "ID.jpg", client: client, intake: client.intake, tax_return: tax_return_1, document_type: "Care Provider Statement", uploaded_by: client }

    before do
      login_as user
    end

    scenario "the Smart Scan column *is* visible for admins" do
      create(:doc_assessment, :pass, document: document_1)
      visit hub_client_documents_path(client_id: client.id)

      within "#document-#{document_1.id}" do
        expect(page).to have_selector('[data-status="pass"]')
      end
    end

    scenario "Smart Scan labels: Pass, Needs review, or blank when not scanned yet" do
      document_fail = create :document, client: client, intake: client.intake, tax_return: tax_return_1
      document_attention = create :document, client: client, intake: client.intake, tax_return: tax_return_1
      document_pending = create :document, client: client, intake: client.intake, tax_return: tax_return_1
      document_unscanned = create :document, client: client, intake: client.intake, tax_return: tax_return_1
      create(:doc_assessment, :pass, document: document_1)
      create(:doc_assessment, :fail, document: document_fail)
      create(:doc_assessment, :attention, document: document_attention)
      create(:doc_assessment, document: document_pending)

      visit hub_client_documents_path(client_id: client.id)

      within "#document-#{document_1.id} .document-column__smart-scan" do
        expect(page).to have_selector('[data-status="pass"]', text: "Pass")
      end
      [document_fail, document_attention].each do |document|
        within "#document-#{document.id} .document-column__smart-scan" do
          expect(page).to have_selector('[data-status="needs-review"]', text: "Needs review")
        end
      end
      [document_pending, document_unscanned].each do |document|
        within "#document-#{document.id} .document-column__smart-scan" do
          expect(page).not_to have_selector(".label--status")
        end
      end
    end

    scenario 'Document form works even if no smartscan assessments' do
      visit hub_client_documents_path(client_id: client.id)
      expect(page).to_not have_selector('[data-status="pass"]')
      click_on "Add document"
      expect(page).to have_text('Add document |')
      expect(page).to have_text('Select file')
    end

    scenario "admin can give feedback on the accuracy of the Smart Scan" do
      assessment = create(:doc_assessment, :pass, document: document_1)
      visit edit_hub_client_document_path(client_id: client.id, id: document_1.id)
      expect(page).to have_text("Is the Smart Scan label correct?")
      find('img[alt="correct"]').ancestor("button").click
      expect(DocAssessmentFeedback.last).to have_attributes(doc_assessment: assessment, user: user, feedback: "correct")

      # feedback box disappears once feedback is given
      expect(page).not_to have_text("Is the Smart Scan label correct?")
    end
  end
end
