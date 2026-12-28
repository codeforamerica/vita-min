module Documents
  class Form1098vliController < DocumentUploadQuestionController
    def self.document_type
      DocumentTypes::Form1098Vli
    end
  end
end
