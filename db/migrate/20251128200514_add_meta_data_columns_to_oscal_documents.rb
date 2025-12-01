class AddMetaDataColumnsToOscalDocuments < ActiveRecord::Migration[8.0]
  def change
    add_column :oscal_documents, :file_name, :string
    add_column :oscal_documents, :file_ext, :string
    add_column :oscal_documents, :file_content_type, :string
    add_column :oscal_documents, :file_size, :integer
  end
end
