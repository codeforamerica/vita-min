FactoryBot.define do
  factory :doc_assessment_review do
    doc_assessment factory: %i[doc_assessment fail]
    user
    previous_document_type { DocumentTypes::CareProviderStatement.key }
    new_document_type { DocumentTypes::Employment.key }
  end
end
