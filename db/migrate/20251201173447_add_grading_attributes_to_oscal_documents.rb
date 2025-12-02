class AddGradingAttributesToOscalDocuments < ActiveRecord::Migration[8.0]
  def change
    add_column :oscal_documents, :is_type_okay, :boolean
    add_column :oscal_documents, :is_well_formed, :boolean
    add_column :oscal_documents, :is_schema_valid, :boolean
    add_column :oscal_documents, :success_messages, :string, array: true
    add_column :oscal_documents, :warning_messages, :string, array: true
    add_column :oscal_documents, :failure_messages, :string, array: true
  end
end
