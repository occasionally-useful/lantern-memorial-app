class CreateBiographies < ActiveRecord::Migration[7.1]
  def change
    create_table :biographies do |t|
      t.references :memorial, null: false, foreign_key: true
      t.text :content
      t.integer :version
      t.string :status

      t.timestamps
    end
  end
end
