class CreateMemories < ActiveRecord::Migration[7.1]
  def change
    create_table :memories do |t|
      t.references :memorial, null: false, foreign_key: true
      t.references :contributor, null: false, foreign_key: true
      t.string :audio_url
      t.text :transcript
      t.integer :duration_seconds
      t.datetime :recorded_at
      t.string :status

      t.timestamps
    end
  end
end
