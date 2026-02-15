# frozen_string_literal: true

class AddFieldsToMemories < ActiveRecord::Migration[7.1]
  def change
    add_column :memories, :original_transcript, :text
    add_column :memories, :edited_at, :datetime
    add_column :memories, :exchanges, :jsonb, default: []  # [{question: "", response: "", timestamp: 0}]
    add_column :memories, :extracted_people, :jsonb, default: []
    add_column :memories, :extracted_places, :jsonb, default: []
    add_column :memories, :extracted_periods, :jsonb, default: []
  end
end
