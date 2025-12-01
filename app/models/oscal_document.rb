class OscalDocument < ApplicationRecord
  validates :signature, uniqueness: true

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
