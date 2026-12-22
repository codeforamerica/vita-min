module Hub
  class DocumentFolderAlertsPresenter
    GENERAL_REQUIREMENT_KEYS = [DocumentTypes::Identity.key, DocumentTypes::SsnItin.key].freeze

    Alert = Data.define(:needs_review_count, :missing_count) do
      def present?
        needs_review_count.positive? || missing_count.positive?
      end
    end

    def initialize(client:, include_needs_review:)
      @client = client
      @include_needs_review = include_needs_review
    end

    def for_general(documents)
      Alert.new(
        needs_review_count: needs_review_count(documents),
        missing_count: missing_general_documents_count
      )
    end

    def for_year(year, documents)
      Alert.new(
        needs_review_count: needs_review_count(documents),
        missing_count: year == missing_documents_year ? missing_year_documents_count : 0
      )
    end

    def missing_documents_year
      return unless missing_year_documents_count.positive?

      intake = @client.intake
      intake.most_recent_filing_year if intake.respond_to?(:most_recent_filing_year)
    end

    private

    def needs_review_count(documents)
      return 0 unless @include_needs_review

      documents.count { |document| document.latest_assessment&.smart_scan_label == :needs_review }
    end

    def missing_general_documents_count
      missing_counts.slice(*GENERAL_REQUIREMENT_KEYS).values.sum
    end

    def missing_year_documents_count
      missing_counts.except(*GENERAL_REQUIREMENT_KEYS).values.sum
    end

    def missing_counts
      @missing_counts ||= @client.required_document_counts.transform_values do |counts|
        counts[:required_count] - counts[:clamped_provided_count]
      end
    end
  end
end
