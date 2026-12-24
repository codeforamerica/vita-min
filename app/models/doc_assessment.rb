# == Schema Information
#
# Table name: doc_assessments
#
#  id                :bigint           not null, primary key
#  confirmed         :boolean
#  error             :text
#  prompt_version    :string           default("v1"), not null
#  raw_response_json :jsonb            not null
#  result_json       :jsonb            not null
#  status            :string           default("pending"), not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  document_id       :bigint           not null
#  input_blob_id     :bigint           not null
#  model_id          :string
#
# Indexes
#
#  index_doc_assessments_on_document_id  (document_id)
#
# Foreign Keys
#
#  fk_rails_...  (document_id => documents.id)
#
class DocAssessment < ApplicationRecord
  belongs_to :document
  has_many :feedbacks, class_name: "DocAssessmentFeedback", dependent: :destroy

  def matches_doc_type_verdict
    result_json&.dig("matches_doc_type_verdict")
  end

  def smart_scan_status
    verdict = matches_doc_type_verdict

    return "pass" if confirmed?
    return "attention" if document&.attachment?
    return "pass" if verdict == "pass"
    return "fail" if verdict.present?

    "attention"
  end

  # Smart Scan has finished with this document: it either produced a result or could not analyze it.
  # status: "pending" and "processing" assessments have not been scanned yet.
  SCANNED_STATUSES = %w[complete failed].freeze

  def scanned?
    SCANNED_STATUSES.include?(status)
  end

  # Status of documents list(based on new figma design):
  #   :pass         - Smart Scan agrees with the client, or a volunteer confirmed it
  #   :needs_review - Smart Scan disagrees ("fail") or could not analyze the doc ("attention")
  #   nil           - not scanned yet, so no label
  def smart_scan_label
    return :pass if smart_scan_status == "pass"
    return nil unless scanned?

    :needs_review
  end

  def explanation
    result_json&.dig("explanation")
  end

  def suggested_document_type
    result_json&.dig("suggested_document_type")
  end
end
