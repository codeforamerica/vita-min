module Portal
  class UploadDocumentsController < PortalController
    include GyrDocuments
    helper_method :prev_path, :next_path, :current_path, :document_type, :destroy_document_path
    layout "document_upload"
    helper_method :document_type_keys, :portal_other_doc_keys
    before_action :set_paper_trail_whodunnit

    def prev_path
      @prev_path
    end

    # Defined as a method rather than `alias next_path portal_overview_documents_path`:
    # Rails 8 defines route URL helpers lazily, so the helper does not yet exist when
    # the class body is evaluated and `alias` raises NameError.
    def next_path
      portal_overview_documents_path
    end

    def index
      @documents = current_client.documents.active
      @can_add_documents = !current_client.tax_returns.all? { |tr| tr.current_state == "file_accepted" }
      @prev_path = portal_root_path
      render layout: "intake"
    end

    def edit
      @prev_path = portal_overview_documents_path
      @form = form_class.new(current_client.intake)
      load_documents(params[:document_type])
    end

    def update
      @prev_path = portal_overview_documents_path
      @form = form_class.new(current_client.intake, form_params)
      if @form.valid?
        @form.save
        if has_all_required_docs?(current_client.intake)
          intake_transition_to(current_client.intake, next_intake_state(current_client.intake),
                               when_current_is: [:intake_in_progress, :intake_needs_doc_help],
                               auto_advanced: true)
        end
        flash[:notice] = I18n.t("portal.upload_documents.success")
        redirect_to portal_upload_documents_path(document_type: form_params[:document_type])
      else
        flash.now[:error] = I18n.t("portal.upload_documents.error")
        load_documents(form_params[:document_type])
        render :edit
      end
    end

    def destroy
      document = current_client.documents.active.find_by(id: params[:id])
      document.destroy if document.present?

      redirect_to portal_upload_documents_path(document_type: params[:document_type])
    end

    private

    def load_documents(document_type_key)
      @documents = current_client.documents.active
      return if document_type_key.blank?

      @document_type = DocumentTypes::ALL_TYPES.find { |doc_type| doc_type.key == document_type_key }
      shown_keys = document_type_key == DocumentTypes::Other.key ? portal_other_doc_keys : document_type_key
      @documents = @documents.where(document_type: shown_keys)
    end

    def document_type
      @document_type || DocumentTypes::Other
    end

    # Redirect back to the page the client deleted from, not to the deleted document's own type,
    # so deleting e.g. a 1099-B from the Other Docs page returns to Other Docs.
    def destroy_document_path(document)
      portal_upload_document_path(id: document.id, document_type: @document_type&.key)
    end

    def form_class
      Portal::DocumentUploadForm
    end

    def form_params
      params.fetch(form_class.form_param, {}).permit(form_class.attribute_names)
    end

    def current_path
      url_for
    end

    def document_type_keys
      current_client.intake.relevant_intake_document_types.map(&:key)
    end

    # Document types shown under "Other Docs", minus any that have their own section
    # for this client (e.g. 1095-A, 1099-R).
    def portal_other_doc_keys
      DocumentTypes::PORTAL_OTHER_DOCS_TYPES.map(&:key) - (document_type_keys - [DocumentTypes::Other.key])
    end

    def user_for_paper_trail
      current_client&.id
    end
  end
end
