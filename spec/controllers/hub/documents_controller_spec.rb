require 'rails_helper'

RSpec.describe Hub::DocumentsController, type: :controller do
  let(:organization) { create :organization }
  let(:user) { create(:user, role: create(:organization_lead_role, organization: organization)) }
  let(:client) { create :client, vita_partner: organization, intake: build(:intake, vita_partner_id: organization.id) }
  let(:user_agent) { "GeckoFox" }
  let(:ip_address) { "127.0.0.1" }

  before do
    request.remote_ip = ip_address
    request.user_agent = user_agent
  end

  describe "#index" do
    let(:params) { { client_id: client.id } }

    it_behaves_like :a_get_action_for_authenticated_users_only, action: :index

    context "as an authenticated user" do
      before { sign_in(user) }

      context "with some existing documents" do
        render_views
        let!(:first_document) {
          create :document,
                 display_name: "some_file.jpg",
                 document_type: "ID",
                 created_at: 2.days.ago,
                 client: client
        }
        let!(:second_document) {
          create :document,
                 display_name: "another_file.pdf",
                 document_type: "F13614C / F15080 2020",
                 created_at: 3.hours.ago,
                 client: client
        }
        let!(:third_document) {
          create :document,
                 display_name: "email-attachment.pdf",
                 document_type: "Email Attachment",
                 created_at: 1.hour.ago,
                 client: client
        }
        let!(:fourth_document) do
          doc = build :document,
                      display_name: "zero-bytes.jpg",
                      document_type: "Email Attachment",
                      created_at: 1.hour.ago,
                      client: client,
                      upload_path: Rails.root.join("spec", "fixtures", "files", "zero-bytes.jpg")
          doc.save(validate: false)
          doc
        end
        let!(:archived_document) { create :archived_document, client: client }

        it "displays all the documents for the client" do
          get :index, params: params

          html = Nokogiri::HTML.parse(response.body)
          first_doc_element = html.at_css("#document-#{first_document.id}")
          expect(first_doc_element).to have_text("ID")
          expect(first_doc_element).to have_text("some_file.jpg")
          document_link = first_doc_element.at_css("a:contains(\"some_file.jpg\")")
          expect(document_link["href"]).to eq hub_client_document_path(client_id: client.id, id: first_document.id)
          second_doc_element = html.at_css("#document-#{second_document.id}")
          expect(second_doc_element).to have_text("F13614C / F15080 2020")
          expect(second_doc_element).to have_text("another_file.pdf")
          third_doc_element = html.at_css("#document-#{third_document.id}")
          expect(third_doc_element).to have_text("Email attachment")
          expect(third_doc_element).to have_text("email-attachment.pdf")
          fourth_doc_element = html.at_css("#document-#{fourth_document.id}")
          expect(fourth_doc_element).to have_text("Email attachment")
          expect(fourth_doc_element).to have_text("zero-bytes.jpg (empty file)")
        end

        it "renders columns in the expected order without a tax return column" do
          get :index, params: params

          html = Nokogiri::HTML.parse(response.body)
          headers = html.css("thead th").map { |th| th.text.squish }
          expect(headers).to eq ["Document type", "Edit", "File Name", "Upload Date", "Uploaded By"]
        end

        it "excludes archived documents but has a link for them in last row of the table" do
          get :index, params: params

          expect(assigns(:documents)).not_to include archived_document
          html = Nokogiri::HTML.parse(response.body)
          expect(html.at_css("tbody tr:last-child a")).to have_text "Archived documents"
        end
      end

      context "with year folders" do
        render_views
        let!(:tax_return) { create :tax_return, client: client, year: 2026 }
        let!(:document) { create :document, client: client, tax_return: tax_return }

        before do
          Flipper.enable(:new_document_tab)
          allow_any_instance_of(Client).to receive(:required_document_counts).and_return(
            { "Form1098" => { required_count: 1, provided_count: 0, clamped_provided_count: 0 } }
          )
          allow_any_instance_of(Intake::GyrIntake).to receive(:most_recent_filing_year).and_return(2026)
          create :doc_assessment, :attention, document: document
        end

        context "as an admin who can see Smart Scan results" do
          let(:user) { create :admin_user }

          it "shows a summary alert in the folder header" do
            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            summary = html.at_css("#document-folder-2026 > summary")
            expect(summary).to have_text "2026"
            expect(summary.at_css(".document-folder__alert").text.squish).to eq "1 document needs review. 1 missing document."
          end

          context "with ID documents that need review or are missing" do
            let!(:id_document) { create :document, client: client, tax_return: nil, document_type: DocumentTypes::Identity.key }

            before do
              allow_any_instance_of(Client).to receive(:required_document_counts).and_return(
                {
                  "Form1098" => { required_count: 1, provided_count: 0, clamped_provided_count: 0 },
                  DocumentTypes::SsnItin.key => { required_count: 1, provided_count: 0, clamped_provided_count: 0 }
                }
              )
              create :doc_assessment, :fail, document: id_document
            end

            it "shows a summary alert in the General Docs header" do
              get :index, params: params

              html = Nokogiri::HTML.parse(response.body)
              summary = html.at_css("#document-folder-general > summary")
              expect(summary).to have_text "General Docs"
              expect(summary.at_css(".document-folder__alert").text.squish).to eq "1 document needs review. 1 missing document."
              expect(html.at_css("#document-folder-2026 > summary .document-folder__alert").text.squish).to eq "1 document needs review. 1 missing document."
            end
          end
        end

        context "as a user who cannot see Smart Scan results" do
          it "only counts missing documents" do
            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            alert = html.at_css("#document-folder-2026 > summary .document-folder__alert")
            expect(alert).to have_text "1 missing document."
            expect(alert).not_to have_text "needs review"
          end
        end

        context "when nothing needs review and nothing is missing" do
          before do
            allow_any_instance_of(Client).to receive(:required_document_counts).and_return({})
            DocAssessment.update_all(result_json: { "matches_doc_type_verdict" => "pass" })
          end

          it "does not show an alert" do
            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            expect(html.at_css("#document-folder-2026 > summary")).to have_text "2026"
            expect(html.at_css(".document-folder__alert")).to be_nil
          end
        end
      end

      context "sorting and ordering" do
        context "with a sort param" do
          let(:params) { { client_id: client.id, column: "created_at", order: "desc" } }
          let!(:earlier_document) { create :document, display_name: "Alligator doc", created_at: 1.hour.ago, client: client }
          let!(:later_document) { create :document, display_name: "Zebra doc", created_at: 1.minute.ago, client: client }

          it "orders documents by that column" do
            get :index, params: params

            expect(assigns[:sort_column]).to eq("created_at")
            expect(assigns[:sort_order]).to eq("desc")
            expect(assigns(:documents)).to eq [later_document, earlier_document]
          end
        end

        context "with sort param of uploaded_by - sorts by uploader name" do
          let(:zed_volunteer) { create :user, name: "Zed Volunteer" }
          let(:bob_volunteer) { create :user, name: "bob Volunteer" }
          let!(:zed_document) { create :document, created_at: 3.days.ago, client: client, uploaded_by: zed_volunteer }
          let!(:client_document) { create :document, created_at: 2.days.ago, client: client, uploaded_by: client }
          let!(:system_document) { create :document, created_at: 1.day.ago, client: client, uploaded_by: nil }
          let!(:bob_document) { create :document, created_at: 1.hour.ago, client: client, uploaded_by: bob_volunteer }

          before { client.intake.update!(preferred_name: "Marge Client") }

          context "ascending" do
            let(:params) { { client_id: client.id, column: "uploaded_by", order: "asc" } }

            it "orders documents case-insensitively by the uploader's displayed name" do
              get :index, params: params

              expect(assigns[:sort_column]).to eq("uploaded_by")
              expect(assigns[:sort_order]).to eq("asc")
              # Auto-generated, bob Volunteer, Marge Client, Zed Volunteer
              expect(assigns(:documents)).to eq [system_document, bob_document, client_document, zed_document]
            end
          end

          context "descending" do
            let(:params) { { client_id: client.id, column: "uploaded_by", order: "desc" } }

            it "reverses the order" do
              get :index, params: params

              expect(assigns(:documents)).to eq [zed_document, client_document, bob_document, system_document]
            end
          end
        end

        context "with the removed tax_return sort param" do
          let!(:identity_document) { create :document, client: client, document_type: DocumentTypes::Identity.key }
          let!(:employment_document) { create :document, client: client, document_type: DocumentTypes::Employment.key }
          let(:params) { { client_id: client.id, column: "tax_return", order: "asc" } }

          it "falls back to sorting by document_type" do
            get :index, params: params

            expect(assigns[:sort_column]).to eq("document_type")
            expect(assigns(:documents)).to eq [employment_document, identity_document]
          end
        end

        context "with no params" do
          let(:params) { { client_id: client.id } }
          let!(:identity_document) { create :document, client: client, document_type: DocumentTypes::Identity.key, display_name: "alligator doc" }
          let!(:employment_document) { create :document, client: client, document_type: DocumentTypes::Employment.key, display_name: "zebra doc" }

          it "defaults to sorting by document_type" do
            get :index, params: params
            expect(assigns[:sort_column]).to eq("document_type")
            expect(assigns[:sort_order]).to eq("asc")
            expect(assigns(:documents)).to eq [employment_document, identity_document]
          end
        end

        context "with bad sort param" do
          let!(:identity_document) { create :document, client: client, document_type: DocumentTypes::Identity.key, display_name: "alligator doc" }
          let!(:employment_document) { create :document, client: client, document_type: DocumentTypes::Employment.key, display_name: "zebra doc" }
          let(:params) { { client_id: client.id, column: "bad_param", order: "nonsensical_order" } }

          it "defaults to sorting by document_type" do
            get :index, params: params

            expect(assigns[:sort_column]).to eq("document_type")
            expect(assigns[:sort_order]).to eq("asc")
            expect(assigns(:documents)).to eq [employment_document, identity_document]
          end
        end
      end

      context "with the new_document_tab flag enabled" do
        render_views
        before { Flipper.enable(:new_document_tab) }

        let(:organization) { create :organization, show_smartscan_ui: true }
        let(:client) { create :client, vita_partner: organization, intake: build(:intake, :filled_out, vita_partner_id: organization.id, had_wages: "yes") }
        let!(:tax_return) { create :tax_return, client: client, year: 2026 }
        let!(:document) { create :document, client: client, tax_return: tax_return, document_type: DocumentTypes::Other.key }
        let!(:identity_document) { create :document, client: client, document_type: DocumentTypes::Identity.key }
        let!(:ssn_document) { create :document, client: client, document_type: DocumentTypes::SsnItin.key }

        it "shows a Missing row for a required type with no upload for that year" do
          get :index, params: params

          html = Nokogiri::HTML.parse(response.body)
          expect(html.css(".index-table__row--missing")).to have_text(DocumentTypes::Employment.label)
          expect(html.css(".index-table__row--missing")).to have_text("Missing")
        end

        it "no longer shows the Missing row once that type is uploaded for the year" do
          create :document, client: client, tax_return: tax_return, document_type: DocumentTypes::Employment.key

          get :index, params: params

          html = Nokogiri::HTML.parse(response.body)
          expect(html.css(".index-table__row--missing")).to be_empty
        end

        it "still shows the year folder and Missing row when the tax return has zero uploads" do
          document.destroy!

          get :index, params: params

          html = Nokogiri::HTML.parse(response.body)
          expect(html).to have_text("2026")
          expect(html.css(".index-table__row--missing")).to have_text(DocumentTypes::Employment.label)
        end

        context "general docs" do
          let!(:identity_document) { nil }
          let!(:ssn_document) { nil }

          it "shows Missing rows for Identity and SsnItin when neither has been uploaded" do
            create :document, client: client, tax_return: tax_return, document_type: DocumentTypes::Employment.key

            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            expect(html.css(".index-table__row--missing")).to have_text(DocumentTypes::Identity.label)
            expect(html.css(".index-table__row--missing")).to have_text(DocumentTypes::SsnItin.label)
          end

          it "no longer shows the Identity Missing row once an identity document is uploaded" do
            create :document, client: client, tax_return: tax_return, document_type: DocumentTypes::Employment.key
            create :document, client: client, document_type: DocumentTypes::Identity.key

            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            expect(html.css(".index-table__row--missing")).not_to have_text(DocumentTypes::Identity.label)
            expect(html.css(".index-table__row--missing")).to have_text(DocumentTypes::SsnItin.label)
          end

          it "links the Request button without a tax_return param" do
            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            missing_row = html.css(".index-table__row--missing").find { |row| row.text.include?(DocumentTypes::Identity.label) }
            request_link = missing_row.css("a").first
            expect(request_link["href"]).to eq(edit_take_action_hub_client_path(id: client.id))
          end
        end

        context "Missing status tooltip" do
          let(:sender) { create :user, name: "Colleen Smallfield" }

          it "shows the last outgoing message, sender, and timestamp" do
            create :outgoing_text_message, client: client, user: sender, body: "In order to continue filing your taxes we need your W-2 from your employer and a copy of your photo ID", created_at: DateTime.new(2026, 9, 26, 15, 0, 0)
            create :incoming_text_message, client: client, body: "Got it, thanks", created_at: DateTime.new(2026, 9, 27, 15, 0, 0)

            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            trigger = html.at_css(".index-table__row--missing [data-status='missing'] button.tooltip")
            expect(trigger["aria-label"]).to eq("Last message sent to client")
            expect(trigger["title"]).to include("\"In order to continue filing your taxes we need your W-2 from your employer...\"")
            expect(trigger["title"]).not_to include("photo ID")
            expect(trigger["title"]).to include("Colleen Smallfield")
            expect(trigger["title"]).not_to include("Got it, thanks")
          end

          it "says no messages have been sent when there are none" do
            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            trigger = html.at_css(".index-table__row--missing [data-status='missing'] button.tooltip")
            expect(trigger["title"]).to eq("No messages sent")
          end
        end

        context "Needs review status tooltip" do
          it "shows the Smart Scan explanation" do
            create :doc_assessment, document: document, status: "complete", result_json: { "matches_doc_type_verdict" => "fail", "explanation" => "No actual document content is visible or readable." }

            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            trigger = html.at_css("#document-#{document.id} [data-status='needs-review'] button.tooltip")
            expect(trigger["aria-label"]).to eq("Why this needs review")
            expect(trigger["title"]).to eq("No actual document content is visible or readable.")
          end

          it "omits the tooltip when Smart Scan gave no explanation" do
            create :doc_assessment, :fail, document: document

            get :index, params: params

            html = Nokogiri::HTML.parse(response.body)
            expect(html.at_css("#document-#{document.id} [data-status='needs-review']")).to be_present
            expect(html.at_css("#document-#{document.id} [data-status='needs-review'] button.tooltip")).to be_nil
          end
        end
      end
    end
  end

  describe "#archived" do
    let(:params) { { client_id: client.id } }

    it_behaves_like :a_get_action_for_authenticated_users_only, action: :archived

    context "as an authenticated user" do
      let!(:not_archived_document) { create :document, client: client }
      let!(:archived_document) { create :archived_document, client: client }
      before { sign_in(user) }

      it "shows only archived documents, no other documents" do
        get :archived, params: params

        expect(assigns(:documents)).to include archived_document
        expect(assigns(:documents)).not_to include not_archived_document
      end

      context "when rendering" do
        render_views

        it "includes a link to return to documents index" do
          get :archived, params: params

          html = Nokogiri::HTML.parse(response.body)
          expect(html.at_css(".actions-section a")).to have_text "Documents"
          expect(html.at_css(".actions-section a")["href"]).to eq hub_client_documents_path(client_id: client)
        end
      end
    end
  end

  describe "#new" do
    let!(:tax_return_1) { create :gyr_tax_return, client: client }
    let!(:tax_return_2) { create :tax_return, client: client, year: 2019 }
    let(:params) do
      { client_id: client.id }
    end

    it_behaves_like :a_get_action_for_authenticated_users_only, action: :new

    context "as an authenticated user" do
      render_views

      before { sign_in user }

      it "lists the available tax returns" do
        get :new, params: params

        tax_return_select = Nokogiri::HTML.parse(response.body).at_css("select#document_tax_return_id")
        expect(tax_return_select).to have_text MultiTenantService.new(:gyr).current_tax_year
        expect(tax_return_select).to have_text "2019"
      end
    end
  end

  describe "#edit" do
    let(:document) { create :document, client: client }
    let(:params) { { id: document.id, client_id: client.id } }

    it_behaves_like :a_get_action_for_authenticated_users_only, action: :edit

    context "as an authenticated user" do
      render_views

      before do
        sign_in user
        create :tax_return, client: client, year: 2021
        create :tax_return, client: client, year: 2019
      end

      it "lists the available tax returns" do
        get :edit, params: params
        tax_return_select = Nokogiri::HTML.parse(response.body).at_css("select#document_tax_return_id")
        expect(tax_return_select).to have_text "2021"
        expect(tax_return_select).to have_text "2019"
      end
    end
  end

  describe "#update" do
    let(:new_display_name) { "New Display Name" }
    let(:new_tax_return) { create :gyr_tax_return, client: client }
    let(:new_doc_type) { DocumentTypes::Employment }
    let(:document) { create :document, client: client, uploaded_by: client }
    let(:new_rotation_angle) {0}
    let(:params) do
      {
        client_id: client.id,
        id: document.id,
        document: {
          display_name: new_display_name,
          tax_return_id: new_tax_return.id,
          document_type: new_doc_type.key,
          archived: "true",
          rotation_angle: new_rotation_angle
        }
      }
    end

    it_behaves_like :a_post_action_for_authenticated_users_only, action: :update

    context "with an authenticated user" do
      before do
        sign_in(user)
        allow(RotateImageJob).to receive(:perform_later).and_call_original
      end

      context "with valid params and no rotation" do
        it "updates the document attributes" do
          post :update, params: params

          expect(response).to redirect_to(hub_client_documents_path(client_id: client.id))
          document.reload
          expect(document.display_name).to eq new_display_name
          expect(document.document_type).to eq new_doc_type.key
          expect(document.tax_return_id).to eq new_tax_return.id
          expect(document.uploaded_by).to eq client
          expect(document.archived).to eq true
          expect(RotateImageJob).not_to have_received(:perform_later)
        end
      end

      context "with valid params and rotation" do
        let(:new_rotation_angle){ 90 }
        it "calls RotateImageJob" do
          post :update, params: params

          expect(RotateImageJob).to have_received(:perform_later)
        end
      end

      context "rotation angle is not a mulptiple of 90" do
        let(:new_rotation_angle){ 100 }
        it "throws a 400 bad request error" do
          post :update, params: params

          expect(response).to be_bad_request
        end
      end

      context "Smart Scan review when the type changes" do
        include ActiveJob::TestHelper

        # created before clear_enqueued_jobs, so the scan a client upload starts on create isn't counted
        let!(:document) { create :document, client: client, uploaded_by: client, document_type: DocumentTypes::CareProviderStatement.key }
        let(:type_params) { { client_id: client.id, id: document.id, document: { document_type: new_doc_type.key } } }

        before { clear_enqueued_jobs }

        [:fail, :attention, :failed].each do |trait|
          context "when the document is Needs review (#{trait})" do
            let!(:assessment) { create(:doc_assessment, trait, document: document) }

            it "records the partner's review, turns the label to Pass and does not re-run Smart Scan" do
              expect {
                post :update, params: type_params
              }.to change(DocAssessmentReview, :count).by(1)

              expect(assessment.reload.review).to have_attributes(
                user: user,
                previous_document_type: DocumentTypes::CareProviderStatement.key,
                new_document_type: new_doc_type.key
              )
              expect(assessment.smart_scan_label).to eq(:pass)
              expect(DocScreenerJob).not_to have_been_enqueued
            end
          end
        end

        context "when the document was already reviewed" do
          let!(:assessment) { create(:doc_assessment, :fail, document: document) }
          let(:first_reviewer) { create :admin_user }
          let!(:review) do
            create(:doc_assessment_review, doc_assessment: assessment, user: first_reviewer,
                   previous_document_type: DocumentTypes::Other.key, new_document_type: DocumentTypes::CareProviderStatement.key)
          end

          it "keeps the first review and does not re-run Smart Scan" do
            expect {
              post :update, params: type_params
            }.not_to change(DocAssessmentReview, :count)

            expect(review.reload).to have_attributes(user: first_reviewer, new_document_type: DocumentTypes::CareProviderStatement.key)
            expect(assessment.reload.smart_scan_label).to eq(:pass)
            expect(DocScreenerJob).not_to have_been_enqueued
          end
        end

        context "when the document is Pass" do
          let!(:assessment) { create(:doc_assessment, :pass, document: document) }

          it "does not record a review or re-run Smart Scan" do
            expect {
              post :update, params: type_params
            }.not_to change(DocAssessmentReview, :count)

            expect(assessment.reload.smart_scan_label).to eq(:pass)
            expect(DocScreenerJob).not_to have_been_enqueued
          end
        end

        context "when the document was confirmed with the green check" do
          let!(:assessment) { create(:doc_assessment, :fail, confirmed: true, document: document) }

          it "does not record a review or re-run Smart Scan" do
            expect {
              post :update, params: type_params
            }.not_to change(DocAssessmentReview, :count)

            expect(assessment.reload.smart_scan_label).to eq(:pass)
            expect(DocScreenerJob).not_to have_been_enqueued
          end
        end

        context "when the document has not been scanned" do
          it "does not record a review and still starts its first scan" do
            expect {
              post :update, params: type_params
            }.not_to change(DocAssessmentReview, :count)

            expect(DocScreenerJob).to have_been_enqueued.with(document.id)
          end
        end

        context "when the type does not change" do
          let!(:assessment) { create(:doc_assessment, :fail, document: document) }
          let(:new_doc_type) { DocumentTypes::CareProviderStatement }

          it "does not record a review" do
            expect {
              post :update, params: type_params.deep_merge(document: { display_name: "Renamed" })
            }.not_to change(DocAssessmentReview, :count)

            expect(assessment.reload.smart_scan_label).to eq(:needs_review)
          end
        end

        context "when the update is invalid" do
          let!(:assessment) { create(:doc_assessment, :fail, document: document) }

          it "does not record a review" do
            expect {
              post :update, params: type_params.deep_merge(document: { document_type: "Nonexistent" })
            }.not_to change(DocAssessmentReview, :count)

            expect(response).to render_template :edit
          end
        end
      end

      context "invalid params" do
        render_views

        let(:params) do
          {
            client_id: client.id,
            id: document.id,
            document: {
              document_type: 'Nonexistent'
            }
          }
        end

        it "renders edit and does not update the document with invalid data" do
          post :update, params: params

          expect(response).to render_template :edit

          document.reload
          expect(document.display_name).not_to eq ''
        end
      end
    end
  end

  describe "#show" do
    let(:document) { create :document, client: client }
    let(:params) { { client_id: client.id, id: document.id }}

    it_behaves_like :a_get_action_for_authenticated_users_only, action: :show

    context "with a signed in user" do
      let(:rspec_document_transient_url) { "https://some-fake-s3-bucket-url.com/document.pdf?sig=whatever&expires=whatever" }
      before do
        sign_in(user)
        allow(subject).to receive(:transient_storage_url).and_return(rspec_document_transient_url)
      end

      it "shows the document" do
        get :show, params: params

        expect(response).to redirect_to(rspec_document_transient_url)
        expect(subject).to have_received(:transient_storage_url).with(document.upload.blob)
      end

      it "creates an access log with the logged in user" do
        expect {
          get :show, params: params
        }.to change(AccessLog, :count).by(1)

        access_log = AccessLog.last
        expect(access_log.user).to eq user
        expect(access_log.record).to eq document
        expect(access_log.event_type).to eq "viewed_document"
        expect(access_log.ip_address).to eq ip_address
        expect(access_log.user_agent).to eq user_agent
      end
    end
  end

  describe "#create" do
    let!(:intake) { client.intake }
    let!(:tax_return) { create :tax_return, client: client, year: 2017 }
    let(:document_type) { DocumentTypes::Form1098E.key }
    let(:upload) { fixture_file_upload("test-pattern.png", "image/png") }

    let(:params) do
      { client_id: client.id,
        document: {
          upload: upload,
          tax_return_id: tax_return.id,
          display_name: "This is a document for the client",
          document_type: document_type
        }
      }
    end

    it_behaves_like :a_post_action_for_authenticated_users_only, action: :create

    context "with an authenticated user" do
      before { sign_in(user) }

      it "appends the document to the client's documents list and redirects to confirm document upload page" do
        expect {
          post :create, params: params
        }.to change(Document, :count).by 1

        latest_doc = Document.last
        expect(latest_doc.document_type).to eq "1098-E"
        expect(latest_doc.upload.filename).to eq "test-pattern.png"
        expect(latest_doc.display_name).to eq "This is a document for the client"
        expect(latest_doc.client).to eq client
        expect(latest_doc.tax_return_id).to eq tax_return.id
        expect(latest_doc.uploaded_by).to eq user
        expect(response).to redirect_to(confirm_hub_client_document_path(id: latest_doc, client_id: client.id))
      end

      context "with no display name, or tax return" do
        let(:params) do
          { client_id: client.id,
            document: {
              upload: fixture_file_upload("test-pattern.png", "image/png"),
              display_name: "",
              document_type: DocumentTypes::Other.key
            }
          }
        end

        it "sets default file name, does not set tax return" do
          post :create, params: params

          latest_doc = Document.last
          expect(latest_doc.display_name).to eq "test-pattern.png"
          expect(latest_doc.tax_return_id).to eq nil
        end
      end

      context "with no file chosen" do
        before do
          params[:document].delete(:upload)
        end

        it "shows a validation error and creates no documents" do
          expect {
            post :create, params: params
          }.not_to change(Document, :count)
          expect(assigns(:document).errors).to include(:upload)
          expect(response).to be_ok
        end
      end

      context "required file types" do
        context "Form 8879 (Unsigned)" do
          render_views

          let(:params) do
            { client_id: client.id,
              document: {
                upload: fixture_file_upload("test-pattern.png", "image/png"),
                tax_return_id: tax_return.id,
                display_name: "This is a document for the client",
                document_type: DocumentTypes::UnsignedForm8879.key
              }
            }
          end

          it "validates that the document is a pdf" do
            post :create, params: params
            expect(assigns(:document).valid?).to eq false

            expect(response).to render_template :new
            expect(response.body).to include "Form 8879 (Unsigned) must be a PDF file"
          end
        end
      end
    end
  end

  describe "#destroy" do
    let(:admin) { create :admin_user }
    let!(:document) { create :document, client: client }
    let(:client) { create :client, intake: build(:intake) }
    before do
      sign_in admin
    end

    context "when client id and documents client dont match" do
      let(:params) do
        {
            id: create(:document),
            client_id: client.id
        }
      end

      it "raises an error and doesnt alter document" do
        expect {
          delete :destroy, params: params
        }.to raise_error ActiveRecord::RecordNotFound

        expect(document.reload.archived).to eq false
      end
    end

    context "with reupload param (after the user clicks no on confirmation page)" do
      let(:params) do
        {
            id: document,
            client_id: client.id,
            reupload: true
        }
      end

      it "renders new page with document params and deletes the original document so that the user can reupload" do
        expect {
          delete :destroy, params: params
        }.to change(client.documents, :count).by(-1)

        expect(response).to render_template :new
      end
    end

    context "without reupload param" do
      let(:params) do
        {
            id: document,
            client_id: client.id
        }
      end

      it "archives the document" do
        expect {
          delete :destroy, params: params
        }.not_to change(client.documents, :count)

        expect(document.reload.archived).to eq true
      end
    end
  end

  describe "#confirm" do
    context "with an authenticated user" do
      before { sign_in(user) }
      let!(:document) { create :document, client: client, tax_return_id: nil }

      context "with no tax return" do
        it "returns 200 OK" do
          get :confirm, params: { client_id: client.id, id: document.id }

          expect(response).to be_ok
        end
      end
    end
  end

  describe "#rerun_screener" do
    let!(:document) { create :document, intake: client.intake }
    let(:params) do
      { client_id: client.id,
        id: document.id,
      }
    end

    before do
      sign_in(user)
    end

    context "when in production" do
      let(:user) { create :admin_user }

      before do
        allow(Rails.env).to receive(:production?).and_return true
      end

      it "returns forbidden" do
        post :rerun_screener, params: params
        expect(response).to be_forbidden
      end
    end

    context "user is not admin" do
      it "returns forbidden" do
        post :rerun_screener, params: params
        expect(response).to be_forbidden
      end
    end

    context "in demo and admin user" do
      let(:user) { create :admin_user }
      before do
        allow(Rails.env).to receive(:demo?).and_return true
        allow(DocScreenerJob).to receive(:perform_now)
      end

      it "run the document screener" do
        post :rerun_screener, params: params
        expect(response).not_to be_forbidden
        expect(DocScreenerJob).to have_received(:perform_now)
        expect(response).to redirect_to edit_hub_client_document_path(params)
      end
    end
  end

  describe "#record_feedback" do
    let(:document) { create :document, intake: client.intake }
    let!(:assessment) { create :doc_assessment, :with_json, document: document }
    let(:params) do
      {
        client_id: client.id,
        id: document.id,
        feedback: "incorrect",
        feedback_notes: "wrong doc type"
      }
    end

    before do
      sign_in(user)
    end

    context "user is not admin" do
      it "returns forbidden" do
        post :record_feedback, params: params
        expect(response).to be_forbidden
      end
    end

    context "in demo and admin user" do
      let(:user) { create :admin_user }

      it "creates a DocAssessmentFeedback record" do
        expect {
          post :record_feedback, params: params
        }.to change(DocAssessmentFeedback, :count).by(1)

        expect(response).not_to be_forbidden
        expect(response).to redirect_to edit_hub_client_document_path({client_id: client.id, id: document.id})

        expect(DocAssessmentFeedback.last.feedback).to eq "incorrect"
        expect(DocAssessmentFeedback.last.feedback_notes).to eq "wrong doc type"
      end
    end
  end
end
