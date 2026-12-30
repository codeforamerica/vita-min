# == Schema Information
#
# Table name: doc_assessment_reviews
#
#  id                     :bigint           not null, primary key
#  new_document_type      :string           not null
#  previous_document_type :string           not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  doc_assessment_id      :bigint           not null
#  user_id                :bigint           not null
#
# Indexes
#
#  index_doc_assessment_reviews_on_doc_assessment_id  (doc_assessment_id) UNIQUE
#  index_doc_assessment_reviews_on_user_id            (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (doc_assessment_id => doc_assessments.id)
#  fk_rails_...  (user_id => users.id)
#

# A Hub user's review of a Needs review document: they changed the type Smart Scan flagged.
# Smart Scan's own result stays on the DocAssessment; this records who changed the type,
# when, and the type before and after. Only the first change per assessment is recorded.
class DocAssessmentReview < ApplicationRecord
  belongs_to :doc_assessment
  belongs_to :user

  validates :previous_document_type, presence: true
  validates :new_document_type, presence: true
end
