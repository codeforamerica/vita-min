module Hub
  class DocumentFoldersPresenter
    Folder = Data.define(:year, :documents, :needs_review_count, :missing_count) do
      def general?
        year.nil?
      end

      def alert?
        needs_review_count.positive? || missing_count.positive?
      end
    end

    def initialize(client:, documents:, include_needs_review:)
      @client = client
      @documents = documents
      @include_needs_review = include_needs_review
    end

    def general_folder
      Folder.new(year: nil, documents: documents_by_year.fetch(nil, []), needs_review_count: 0, missing_count: 0)
    end

    def year_folders
      years.map do |year|
        year_documents = documents_by_year.fetch(year, [])
        Folder.new(
          year: year,
          documents: year_documents,
          needs_review_count: needs_review_count(year_documents),
          missing_count: year == missing_documents_year ? missing_documents_count : 0
        )
      end
    end

    private

    def documents_by_year
      @documents_by_year ||= @documents.group_by { |document| document.tax_return&.year }
    end

    def years
      years = @client.tax_returns.map(&:year) + documents_by_year.keys.compact
      years << missing_documents_year if missing_documents_count.positive?
      years.compact.uniq.sort.reverse
    end

    def needs_review_count(documents)
      return 0 unless @include_needs_review

      documents.count do |document|
        document.assessments.max_by(&:created_at)&.smart_scan_status == "attention"
      end
    end

    def missing_documents_count
      @missing_documents_count ||= @client.required_document_counts.values.sum do |counts|
        counts[:required_count] - counts[:clamped_provided_count]
      end
    end

    def missing_documents_year
      intake = @client.intake
      intake.most_recent_filing_year if intake.respond_to?(:most_recent_filing_year)
    end
  end
end
