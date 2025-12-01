class AddSignatureUniqueIndexToOscalDocument < ActiveRecord::Migration[8.0]
  def change
    add_index(:oscal_documents, :signature, unique: true)
  end
end
