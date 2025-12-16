module ApplicationHelper
  # Quick way to automate pretty page titles.
  def view_title(page_title)
    content_for(:title) { "oscalator || #{ page_title }" }
  end

  # Quick way to highlight active navigation bar areas.
  def is_active(controller)
    params[:controller] == controller ? "active" : nil
  end

  def row_check(check)
    render "shared/row_check", check: check
  end

  def lorem
    render "shared/lorem"
  end

  def oscal_layers_table(oscal_layers)
    render "/oscal_layers/shared/oscal_layers_table", oscal_layers: oscal_layers
  end

  def oscal_models_table(oscal_models)
    render "/oscal_models/shared/oscal_models_table", oscal_models: oscal_models
  end

  def oscal_references_table(oscal_references)
    render "/oscal_references/shared/oscal_references_table", oscal_references: oscal_references
  end

  def oscal_schemas_table(oscal_schemas)
    render "/oscal_schemas/shared/oscal_schemas_table", oscal_schemas: oscal_schemas
  end

  def oscal_documents_table(oscal_documents)
    render "/oscal_documents/shared/oscal_documents_table", oscal_documents: oscal_documents
  end
end
