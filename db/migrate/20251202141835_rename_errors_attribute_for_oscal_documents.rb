class RenameErrorsAttributeForOscalDocuments < ActiveRecord::Migration[8.0]
  def change
    remove_column :oscal_documents, :errors
    add_column :oscal_documents, :messages, :string, array: true
  end
end
