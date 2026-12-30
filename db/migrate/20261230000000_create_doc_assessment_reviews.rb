class CreateDocAssessmentReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :doc_assessment_reviews do |t|
      t.references :doc_assessment, null: false, foreign_key: true, index: { unique: true }
      t.references :user, null: false, foreign_key: true
      t.string :previous_document_type, null: false
      t.string :new_document_type, null: false
      t.timestamps
    end
  end
end
