module OscalSchemasHelper
  def oscal_schemas_form(disabled = false)
    render "/oscal_schemas/shared/oscal_schemas_form", disabled: disabled
  end
end