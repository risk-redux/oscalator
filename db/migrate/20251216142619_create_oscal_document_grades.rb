class CreateOscalDocumentGrades < ActiveRecord::Migration[8.0]
  def change
    create_table :oscal_document_grades do |t|
      t.integer :oscal_document_id
      t.string :grade_type
      t.string :title
      t.text :body

      t.timestamps
    end

    remove_column :oscal_documents, :messages
  end
end
