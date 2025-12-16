class OscalDocument < ApplicationRecord
  validates :signature, uniqueness: true
  belongs_to :oscal_schema, optional: true
  has_many :oscal_document_grades

  def short_sig(length)
    unless self.signature.nil?
      if length < (self.signature.length / 2)
        start = self.signature.slice(0, length)
        final = self.signature.slice(self.signature.length - length, self.signature.length)

        return "#{ start } ... #{ final }"
      else
        return self.signature
      end
    else
      return "nil"
    end
  end
end
