# frozen_string_literal: true

class Memorial < ApplicationRecord
  belongs_to :user
  has_many :contributors, dependent: :destroy
  has_many :memories, dependent: :destroy
  has_many :biographies, dependent: :destroy

  validates :name, presence: true
  validates :invite_token, presence: true, uniqueness: true

  before_validation :generate_invite_token, on: :create

  scope :published, -> { where(published: true) }

  def full_name
    name
  end

  def years_lived
    return nil unless birth_date && death_date
    "#{birth_date.year}–#{death_date.year}"
  end

  def memory_count
    memories.count
  end

  def latest_biography
    biographies.where(status: 'complete').order(version: :desc).first
  end

  private

  def generate_invite_token
    self.invite_token ||= SecureRandom.urlsafe_base64(16)
  end
end
