# frozen_string_literal: true

class Biography < ApplicationRecord
  belongs_to :memorial

  validates :version, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :status, inclusion: { in: %w[generating complete failed] }

  scope :complete, -> { where(status: 'complete') }
  scope :latest, -> { order(version: :desc).first }

  before_validation :set_defaults, on: :create

  def complete?
    status == 'complete'
  end

  def word_count
    return 0 unless content.present?
    content.split.size
  end

  private

  def set_defaults
    self.status ||= 'generating'
    self.version ||= (memorial&.biographies&.maximum(:version) || 0) + 1
  end
end
