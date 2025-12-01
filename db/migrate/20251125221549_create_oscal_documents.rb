class CreateOscalDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :oscal_documents do |t|
      t.string :title
      t.integer :oscal_schema_id
      t.text :blob
      t.string :signature

      t.timestamps
    end
  end
end
