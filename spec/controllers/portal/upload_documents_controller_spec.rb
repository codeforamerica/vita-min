require "rails_helper"

describe Portal::UploadDocumentsController do
  describe "#index" do
    it_behaves_like :a_get_action_for_authenticated_clients_only, action: :edit

    context "when authenticated" do
      let(:client) { create :client, intake: (build :intake), current_sign_in_at: Time.now }
      let!(:active_document) { create :document, client: client }
      let!(:archived_document) { create :document, client: client, archived: true }

      before do
        sign_in client
      end

      it "renders a list of active documents" do
        get :index
        expect(assigns[:documents]).to match_array([active_document])
      end

      context "Other Docs section" do
        render_views

        let(:intake) { build :intake, bought_marketplace_health_insurance: bought_marketplace_health_insurance }
        let(:client) { create :client, intake: intake, current_sign_in_at: Time.now }
        let(:bought_marketplace_health_insurance) { "no" }
        let!(:other_doc) { create :document, client: client, intake: intake, document_type: DocumentTypes::Other.key }
        let!(:form_1099_b) { create :document, client: client, intake: intake, document_type: DocumentTypes::Form1099B.key }
        let!(:email_attachment) { create :document, client: client, intake: intake, document_type: DocumentTypes::EmailAttachment.key }
        let!(:form_w7) { create :document, client: client, intake: intake, document_type: DocumentTypes::FormW7.key }
        let!(:form_1095_a) { create :document, client: client, intake: intake, document_type: DocumentTypes::Form1095A.key }
        let!(:personal_ledger) { create :document, client: client, intake: intake, document_type: DocumentTypes::PersonalLedger.key }
        let!(:archived_1099_b) { create :document, client: client, intake: intake, document_type: DocumentTypes::Form1099B.key, archived: true }

        def other_docs_section
          Nokogiri::HTML.parse(response.body).at_css("#other-docs")
        end

        it "lists documents of every Other Docs type, excluding archived and non-client-facing types" do
          get :index

          [other_doc, form_1099_b, email_attachment, form_w7, form_1095_a].each do |document|
            expect(other_docs_section.at_css("a[href='#{portal_document_path(id: document.id)}']")).to be_present
          end
          [personal_ledger, archived_1099_b].each do |document|
            expect(response.body).not_to include(portal_document_path(id: document.id))
          end
        end

        context "when the client has a separate 1095-A section" do
          let(:bought_marketplace_health_insurance) { "yes" }

          it "shows the 1095-A only in its own section" do
            get :index

            expect(other_docs_section.at_css("a[href='#{portal_document_path(id: form_1095_a.id)}']")).to be_nil
            expect(Nokogiri::HTML.parse(response.body).at_css("[id='1095_a-docs'] a[href='#{portal_document_path(id: form_1095_a.id)}']")).to be_present
          end
        end
      end
    end
  end

  describe "#edit" do
    it_behaves_like :a_get_action_for_authenticated_clients_only, action: :edit
    it_behaves_like :a_get_action_redirects_for_show_still_needs_help_clients, action: :edit

    context "when authenticated" do
      let(:client) { create :client, intake: (build :intake), current_sign_in_at: Time.now }

      before do
        sign_in client
      end

      it "renders the document_upload layout" do
        get :edit
        expect(response).to render_template(:edit, layout: :document_upload)
      end

      context "when a documents request exists for the session" do
        let(:requested_docs_double) { double Portal::DocumentUploadForm }
        before do
          5.times do
            create(:document, intake: client.intake, document_type: 'ID')
          end
          create(:document, intake: client.intake, document_type: 'ID', archived: true)
          allow(Portal::DocumentUploadForm).to receive(:new).and_return requested_docs_double
        end

        it "assigns existing active documents for the intake of the matching type to @documents" do
          get :edit, params: { type: 'ID' }
          expect(assigns(:documents).length).to eq 5
        end

        it "instantiates a form object" do
          get :edit
          expect(assigns(:form)).to eq requested_docs_double
          expect(Portal::DocumentUploadForm).to have_received(:new).with(client.intake)
        end
      end

      context "when the document type is Other" do
        let!(:other_doc) { create :document, client: client, intake: client.intake, document_type: DocumentTypes::Other.key }
        let!(:form_1099_b) { create :document, client: client, intake: client.intake, document_type: DocumentTypes::Form1099B.key }
        let!(:personal_ledger) { create :document, client: client, intake: client.intake, document_type: DocumentTypes::PersonalLedger.key }

        it "assigns active documents of every Other Docs type" do
          get :edit, params: { document_type: DocumentTypes::Other.key }

          expect(assigns(:document_type)).to eq DocumentTypes::Other
          expect(assigns(:documents)).to match_array([other_doc, form_1099_b])
        end

        it "returns to the Other Docs page after deleting a document of another type" do
          get :edit, params: { document_type: DocumentTypes::Other.key }

          expect(controller.send(:destroy_document_path, form_1099_b))
            .to eq portal_upload_document_path(id: form_1099_b.id, document_type: DocumentTypes::Other.key)
        end
      end
    end
  end

  describe "#update" do
    let(:requested_docs_double) { double Portal::DocumentUploadForm}
    before { allow(Portal::DocumentUploadForm).to receive(:new).and_return requested_docs_double }
    it_behaves_like :a_post_action_for_authenticated_clients_only, action: :update
    let(:client) { intake.client }
    let(:intake) { create :intake }

    context "when authenticated" do
      before { sign_in client }

      context "when upload is successful" do
        before do
          allow(requested_docs_double).to receive(:valid?).and_return true
          allow(requested_docs_double).to receive(:save).and_return true
        end

        it "sets a flash message and redirects to new action" do
          put :update
          expect(response).to redirect_to portal_upload_documents_path
          expect(flash[:notice]).to eq I18n.t("portal.upload_documents.success")
        end

        context "when client's tax returns are in not ready or needs doc help" do
          let!(:not_ready_tax_return) { create :gyr_tax_return, :intake_in_progress, client: client }
          let!(:needs_doc_help_tax_return) { create :tax_return, :intake_needs_doc_help, year: 2020, client: client }
          let!(:in_review_tax_return) { create :tax_return, :intake_reviewing, year: 2019, client: client }

          context "when all required documents are present" do
            before do
              create :document, intake: intake, document_type: DocumentTypes::PrimaryIdentification::Passport.key
              create :document, intake: intake, document_type: DocumentTypes::SecondaryIdentification::Ssn.key
            end

            it "updates those tax return statuses to ready for review" do
              put :update

              expect(not_ready_tax_return.reload.current_state).to eq "intake_ready"
              expect(needs_doc_help_tax_return.reload.current_state).to eq "intake_ready"
              expect(in_review_tax_return.reload.current_state).to eq "intake_reviewing"
            end
          end

          context "when required documents are missing" do
            before do
              intake.update(had_retirement_income: "yes")
              create :document, intake: intake, document_type: DocumentTypes::PrimaryIdentification::Passport.key
              create :document, intake: intake, document_type: DocumentTypes::SecondaryIdentification::Ssn.key
            end

            it "does not change any tax return statuses" do
              expect {
                put :update
              }.not_to change(TaxReturnTransition, :count)

              expect(not_ready_tax_return.reload.current_state).to eq "intake_in_progress"
              expect(needs_doc_help_tax_return.reload.current_state).to eq "intake_needs_doc_help"
              expect(in_review_tax_return.reload.current_state).to eq "intake_reviewing"
            end
          end
        end
      end

      context "when upload is not successful" do
        before do
          allow(requested_docs_double).to receive(:valid?).and_return false
        end

        it "displays an error message and renders new action" do
          put :update
          expect(response).to render_template :edit
          expect(flash[:error]).to eq I18n.t("portal.upload_documents.error")
        end

        context "when a document_type param is present" do
          let!(:id_document) { create :document, client: client, document_type: "ID" }

          it "preserves @document_type and filters @documents to that type" do
            put :update, params: { portal_document_upload_form: { document_type: "ID" } }
            expect(assigns(:document_type).key).to eq "ID"
            expect(assigns(:documents)).to match_array([id_document])
          end
        end

        context "when no document_type param is present" do
          let!(:document) { create :document, client: client }

          it "assigns all active documents and leaves @document_type nil" do
            put :update
            expect(assigns(:document_type)).to be_nil
            expect(assigns(:documents)).to match_array([document])
          end
        end
      end
    end
  end

  describe "#destroy" do
    let(:client) { create :client }
    let(:params) { { id: client.documents.first.id } }
    before { create :document, client: client }

    it_behaves_like :a_post_action_for_authenticated_clients_only, action: :destroy

    context "when authenticated" do
      before { sign_in client }

      context "when the provided document belongs to the client" do
        it "deletes the document and redirects" do
          expect {
            delete :destroy, params: params
          }.to change(client.documents, :count).by(-1)
          expect(response).to redirect_to portal_upload_documents_path
        end

        it "records a paper trail" do
          delete :destroy, params: params

          expect(PaperTrail::Version.last.event).to eq "destroy"
          expect(PaperTrail::Version.last.whodunnit).to eq client.id.to_s
        end
      end

      context "when the provided document does not belong to the client" do
        let!(:document) { create :document }

        it "does not delete the document" do
          expect {
            delete :destroy, params: { id: document.id }
          }.not_to change(Document, :count)
          expect(response).to redirect_to portal_upload_documents_path
        end
      end

      context "when the document is archived" do
        let!(:document) { create :document, archived: true, client: client }

        it "does not delete the document" do
          expect {
            delete :destroy, params: { id: document.id }
          }.not_to change(Document, :count)
          expect(response).to redirect_to portal_upload_documents_path
        end
      end
    end
  end
end
