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
  has_one :review, class_name: "DocAssessmentReview", dependent: :destroy

  def matches_doc_type_verdict
    result_json&.dig("matches_doc_type_verdict")
  end

  def smart_scan_status
    verdict = matches_doc_type_verdict

    return "pass" if (verdict == "pass" || confirmed?)
    return "fail" if verdict.present?

    "attention"
  end

  # Smart Scan has finished with this document: it either produced a result or could not analyze it.
  # status: "pending" and "processing" assessments have not been scanned yet.
  SCANNED_STATUSES = %w[complete failed].freeze

  def scanned?
    SCANNED_STATUSES.include?(status)
  end

  # A Hub user changed the type of this document while it was Needs review
  def reviewed?
    review.present?
  end

  # Status of documents list(based on new figma design):
  #   :pass         - Smart Scan agrees with the client, a volunteer confirmed it, or a volunteer changed its type
  #   :needs_review - Smart Scan disagrees ("fail") or could not analyze the doc ("attention")
  #   nil           - not scanned yet, so no label
  def smart_scan_label
    return :pass if smart_scan_status == "pass" || reviewed?
    return nil unless scanned?

    :needs_review
  end

  # Records a Hub user's type change on a Needs review document, which turns its label to Pass.
  # Only the first change is recorded; Pass and unscanned documents are left alone.
  def record_type_review!(user:, previous_document_type:, new_document_type:)
    return unless smart_scan_label == :needs_review

    create_review!(user: user, previous_document_type: previous_document_type, new_document_type: new_document_type)
  end

  def explanation
    result_json&.dig("explanation")
  end

  def suggested_document_type
    result_json&.dig("suggested_document_type")
  end
end
