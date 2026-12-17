module CompletesYesNoQuestionsConcern
  extend ActiveSupport::Concern

  private

  def after_update_success
    current_intake.update(completed_yes_no_questions_at: DateTime.current) if current_intake.completed_yes_no_questions_at.nil?
    GenerateF13614cPdfJob.perform_later(current_intake.id, "Preliminary 13614-C.pdf")
  end
end
