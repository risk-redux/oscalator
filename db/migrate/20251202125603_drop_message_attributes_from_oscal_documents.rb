class DropMessageAttributesFromOscalDocuments < ActiveRecord::Migration[8.0]
  def change
    remove_column :oscal_documents, :success_messages, :string
    remove_column :oscal_documents, :warning_messages, :string
    remove_column :oscal_documents, :failure_messages, :string

    add_column :oscal_documents, :errors, :string, array: true
  end
end
