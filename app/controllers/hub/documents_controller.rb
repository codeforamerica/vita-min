module Hub
  class DocumentsController < Hub::BaseController
    include FilesConcern
    load_and_authorize_resource :client
    load_and_authorize_resource through: :client
    load_and_authorize_resource :doc_assessment, :doc_assessment_feedback, :only => [:rerun_screener, :record_feedback]
    before_action :load_document_type_options
    helper_method :transient_storage_url

    layout "hub"

    def index
      @client = Hub::ClientsController::HubClientPresenter.new(@client)
      @documents = sorted_documents.active
      @use_folders = Flipper.enabled?(:new_document_tab)
      if @use_folders
        @folder_alerts = Hub::DocumentFolderAlertsPresenter.new(
          client: @client,
          include_needs_review: can?(:read, DocAssessment)
        )
        @grouped_documents = group_documents_into_folders(
          @documents.includes(latest_assessment: :review),
          extra_years: [@folder_alerts.missing_documents_year].compact
        )
        @last_outgoing_message_summary = RecentMessageSummaryService.outgoing_messages([@client.id])[@client.id]
      end
    end

    def archived
      @client = Hub::ClientsController::HubClientPresenter.new(@client)
      @documents = sorted_documents.archived
      @show_archived_index = true
      render :index
    end

    def show
      log_document_access!
      redirect_to transient_storage_url(@document.upload.blob), allow_other_host: true
    end

    def confirm; end

    def new; end

    def edit; end

    def create
      @document = @client.documents.new(document_params.merge({ uploaded_by: current_user }))
      render :new and return unless @document.save

      redirect_to confirm_hub_client_document_path(id: @document)
    end

    def update
      if params[:document][:rotation_angle].to_i % 90 != 0
        return head :bad_request
      end
      if update_document_and_record_review
        if params[:document][:rotation_angle].to_i > 0
          RotateImageJob.perform_later(@document, params[:document][:rotation_angle])
        end
        redirect_to hub_client_documents_path(client_id: @document.client.id)
      else
        render :edit
      end
    end

    def destroy
      if params[:reupload].present?
        @document.destroy!

        flash[:notice] = "Please upload correct document for #{@client.legal_name}."
        render :new and return
      else
        @document.update(archived: true)
        flash[:notice] = "Document archived."
      end

      redirect_back(fallback_location: hub_client_documents_path)
    end

    def rerun_screener
      return head :forbidden if acts_like_production?

      DocScreenerJob.perform_now(@document.id)

      redirect_back(fallback_location: edit_hub_client_document_path(client_id: @document.client.id, id: @document), notice: "Re-ran document screening.")
    end

    def record_feedback
      DocAssessmentFeedback.create!(
        doc_assessment: @document.latest_assessment,
        user: current_user,
        feedback: params[:feedback],
        feedback_notes: params[:feedback_notes]
      )

      redirect_back fallback_location: edit_hub_client_document_path(client_id: @document.client.id, id: @document)
    end

    private

    # Changing the type of a Needs review document records the partner's review, which turns it to Pass
    def update_document_and_record_review
      previous_document_type = @document.document_type

      Document.transaction do
        next false unless @document.update(document_params)

        if @document.saved_change_to_document_type?
          @document.latest_assessment&.record_type_review!(
            user: current_user,
            previous_document_type: previous_document_type,
            new_document_type: @document.document_type
          )
        end
        true
      end
    end

    def load_document_type_options
      @document_type_options = [DocumentTypes::Identity, DocumentTypes::SsnItin] + (DocumentTypes::ALL_TYPES - DocumentTypes::IDENTITY_TYPES - DocumentTypes::SECONDARY_IDENTITY_TYPES)
    end

    def sorted_documents
      @sort_order = sort_order
      @sort_column = sort_column
      documents = @documents.except(:order).includes(:uploaded_by)
      return documents.order({ @sort_column => @sort_order }) unless @sort_column == "uploaded_by"

      documents
        .joins("LEFT JOIN users uploaded_by_users ON documents.uploaded_by_type = 'User' AND uploaded_by_users.id = documents.uploaded_by_id")
        .joins("LEFT JOIN intakes uploaded_by_intakes ON documents.uploaded_by_type = 'Client' AND uploaded_by_intakes.client_id = documents.uploaded_by_id")
        .order(Arel.sql(uploaded_by_sort_sql))
    end

    # Mirrors Document#uploaded_by_name_label so the column sorts by the name volunteers see.
    def uploaded_by_sort_sql
      system_label = Document.connection.quote(I18n.t("hub.documents.index.system_generated_doc"))
      direction = @sort_order == "desc" ? "DESC" : "ASC"
      <<~SQL.squish
        LOWER(CASE documents.uploaded_by_type
          WHEN 'User' THEN uploaded_by_users.name
          WHEN 'Client' THEN uploaded_by_intakes.preferred_name
          ELSE #{system_label}
        END) #{direction}, documents.id #{direction}
      SQL
    end

    def log_document_access!
      AccessLog.create!(
        user: current_user,
        record: @document,
        created_at: DateTime.now,
        event_type: "viewed_document",
        ip_address: request.remote_ip,
        user_agent: request.user_agent,
      )
    end

    def document_params
      params.require(:document).permit(:document_type, :display_name, :tax_return_id, :archived, :upload)
    end

    def sort_column
      %w[created_at display_name document_type uploaded_by].include?(params[:column]) ? params[:column] : "document_type"
    end

    def sort_order
      %w[asc desc].include?(params[:order]) ? params[:order] : "asc"
    end

    GENERAL_DOC_TYPES = (DocumentTypes::IDENTITY_TYPES + DocumentTypes::SECONDARY_IDENTITY_TYPES).map(&:key).to_set.freeze

    def group_documents_into_folders(documents, extra_years: [])
      general_docs = []
      docs_by_tax_return_id = Hash.new { |hash, key| hash[key] = [] }

      documents.includes(:tax_return).each do |doc|
        if doc.tax_return.nil? || GENERAL_DOC_TYPES.include?(doc.document_type)
          general_docs << doc
        else
          docs_by_tax_return_id[doc.tax_return_id] << doc
        end
      end

      year_folders = @client.tax_returns.to_h do |tax_return|
        [tax_return.year, { tax_return: tax_return, documents: docs_by_tax_return_id[tax_return.id] }]
      end
      extra_years.each { |year| year_folders[year] ||= { tax_return: nil, documents: [] } }

      { general: general_docs, years: year_folders.sort_by { |year, _| -year } }
    end
  end
end
