# frozen_string_literal: true

class AddWizardFieldsToMemorials < ActiveRecord::Migration[7.1]
  def change
    # Step 1: About them
    add_column :memorials, :nickname, :string
    add_column :memorials, :about_text, :text
    
    # Step 2: Key details
    add_column :memorials, :birthplace, :string
    add_column :memorials, :birth_date_approximate, :boolean, default: false
    add_column :memorials, :places, :jsonb, default: []  # [{city: "", years: ""}]
    add_column :memorials, :key_people, :jsonb, default: []  # [{name: "", relationship: ""}]
    
    # Step 3: Seed questions
    add_column :memorials, :seed_questions, :jsonb, default: []
    
    # Step 4: Activation
    add_column :memorials, :status, :string, default: 'draft'  # draft, active, complete
    add_column :memorials, :activated_at, :datetime
    add_column :memorials, :wizard_step, :integer, default: 1
    
    # Notification preferences
    add_column :memorials, :notify_on_memory, :boolean, default: true
    add_column :memorials, :notify_on_complete, :boolean, default: true
    add_column :memorials, :notify_on_biography, :boolean, default: true
  end
end
