# frozen_string_literal: true

class Memory < ApplicationRecord
  belongs_to :memorial
  belongs_to :contributor, optional: true

  validates :audio_url, presence: true
  validates :status, inclusion: { in: %w[pending transcribing complete failed] }

  scope :pending, -> { where(status: 'pending') }
  scope :complete, -> { where(status: 'complete') }
  scope :with_transcript, -> { where.not(transcript: [nil, '']) }

  before_validation :set_default_status, on: :create

  def transcribed?
    transcript.present?
  end

  def duration_formatted
    return nil unless duration_seconds
    minutes = duration_seconds / 60
    seconds = duration_seconds % 60
    format('%d:%02d', minutes, seconds)
  end

  private

  def set_default_status
    self.status ||= 'pending'
  end
end
