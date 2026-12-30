require "rails_helper"

RSpec.describe DocAssessmentReview, type: :model do
  describe "validations" do
    it "is valid with a user, an assessment and both document types" do
      expect(build(:doc_assessment_review)).to be_valid
    end

    it "requires the previous and new document types" do
      review = build(:doc_assessment_review, previous_document_type: nil, new_document_type: nil)

      expect(review).not_to be_valid
      expect(review.errors).to include(:previous_document_type, :new_document_type)
    end

    it "requires a user" do
      expect(build(:doc_assessment_review, user: nil)).not_to be_valid
    end
  end

  it "allows only one review per assessment" do
    review = create(:doc_assessment_review)

    expect {
      create(:doc_assessment_review, doc_assessment: review.doc_assessment)
    }.to raise_error(ActiveRecord::RecordNotUnique)
  end
end
