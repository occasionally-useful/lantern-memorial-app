class CreateMemorials < ActiveRecord::Migration[7.1]
  def change
    create_table :memorials do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.date :birth_date
      t.date :death_date
      t.string :photo_url
      t.text :description
      t.string :invite_token
      t.boolean :published

      t.timestamps
    end
    add_index :memorials, :invite_token, unique: true
  end
end
