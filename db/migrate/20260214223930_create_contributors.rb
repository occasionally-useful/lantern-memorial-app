class CreateContributors < ActiveRecord::Migration[7.1]
  def change
    create_table :contributors do |t|
      t.references :memorial, null: false, foreign_key: true
      t.string :name
      t.string :email
      t.string :token

      t.timestamps
    end
    add_index :contributors, :token, unique: true
  end
end
