module OscalModelsHelper
  def oscal_models_form(disabled = false)
    render "/oscal_models/shared/oscal_models_form", disabled: disabled
  end
end
