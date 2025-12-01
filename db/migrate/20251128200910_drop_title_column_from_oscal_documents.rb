class DropTitleColumnFromOscalDocuments < ActiveRecord::Migration[8.0]
  def change
    remove_column :oscal_documents, :title, :string
  end
end
