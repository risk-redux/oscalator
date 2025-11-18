module OscalReferencesHelper
  def oscal_references_form(disabled = false)
    render "/oscal_references/shared/oscal_references_form", disabled: disabled
  end
end
