class ModifySchemaAttributes < ActiveRecord::Migration[8.0]
  def change
    remove_column :oscal_models, :xml_node
    
    add_column :oscal_schemas, :top_node, :string
  end
end
