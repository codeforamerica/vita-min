class DocScreenerJob < ApplicationJob
  # Failures caused by the uploaded file itself; retrying won't help, so we record them
  # on the assessment instead of raising to Sentry
  FILE_ERRORS = [
    Aws::BedrockRuntime::Errors::ValidationException,
    BedrockDocScreener::UnsupportedMediaTypeError,
    BedrockDocScreener::ImageTooLargeError,
    MiniMagick::Error,
    MiniMagick::Invalid
  ].freeze

  RELABEL_MIN_CONFIDENCE = 0.95

  def perform(document_id)
    return if Flipper.enabled?(:disable_ai_doc_screener)

    document = Document.find(document_id)
    return unless document.upload.attached?
    # text files (including the placeholders made for unusable email attachments) have no image to screen
    return if document.upload.content_type.to_s.start_with?("text/plain")

    assessment = screen(document)
    relabel_attachment(document, assessment)
  end

  def priority
    PRIORITY_LOW
  end

  private

  def screen(document)
    assessment = find_or_create_assessment_for(document)

    assessment.update!(
      status: "processing",
      model_id: BedrockDocScreener::MODEL_ID,
      error: nil
    )

    result_json, raw_response_json = BedrockDocScreener.screen_document!(document: document)

    assessment.update!(
      status: "complete",
      result_json: result_json,
      raw_response_json: raw_response_json
    )
    assessment
  rescue *FILE_ERRORS => e
    assessment&.update!(
      status: "failed",
      error: "#{e.class}: #{e.message}"
    )
    assessment
  rescue => e
    assessment&.update!(
      status: "failed",
      error: "#{e.class}: #{e.message}",
      # keep Bedrock's response when we got one, so failures can be diagnosed (e.g. stop_reason)
      raw_response_json: e.try(:raw_response_json) || {}
    )
    raise
  end

  def relabel_attachment(document, assessment)
    return unless assessment&.status == "complete"

    document.reload
    return unless document.attachment?
    return unless document.smart_scan_enabled_for_client?
    return if document.assessments.where(status: "complete").where.not(id: assessment.id).exists?

    suggested_type = assessment.suggested_document_type
    return if suggested_type.blank? || Document::ATTACHMENT_TYPES.include?(suggested_type)
    return if assessment.result_json["confidence"].to_f < RELABEL_MIN_CONFIDENCE

    document.update(document_type: suggested_type)
  end

  def find_or_create_assessment_for(document)
    attrs = {
      document_id: document.id,
      prompt_version: BedrockDocScreener::PROMPT_VERSION,
      input_blob_id: document.upload.blob_id
    }

    DocAssessment.transaction do
      assessment = DocAssessment.lock.find_by(attrs)
      if assessment.nil? || assessment.status == "complete"
        assessment = DocAssessment.create!(attrs)
      end
      assessment
    end
  rescue ActiveRecord::RecordNotUnique
    retry
  end
end
