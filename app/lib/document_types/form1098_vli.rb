module DocumentTypes
  class Form1098Vli < DocumentType
    class << self
      def description
        "Tracks the 1098-VLI (vehicle loan interest) for the new car-loan interest deduction."
      end

      def key
        "1098-VLI"
      end
    end
  end
end
