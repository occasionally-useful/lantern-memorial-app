# frozen_string_literal: true

class AddFieldsToContributors < ActiveRecord::Migration[7.1]
  def change
    add_column :contributors, :relationship, :string
    add_column :contributors, :personal_note, :text
    add_column :contributors, :send_biography, :boolean, default: false
    add_column :contributors, :status, :string, default: 'invited'  # invited, recording, completed
    add_column :contributors, :session_limit, :integer
    add_column :contributors, :sessions_used, :integer, default: 0
    add_column :contributors, :preset_relationship, :string
    add_column :contributors, :link_active, :boolean, default: true
    add_column :contributors, :first_access_at, :datetime
    add_column :contributors, :last_access_at, :datetime
  end
end
