# frozen_string_literal: true

class Contributor < ApplicationRecord
  belongs_to :memorial
  has_many :memories, dependent: :destroy

  validates :name, presence: true
  validates :token, presence: true, uniqueness: true

  before_validation :generate_token, on: :create

  def memory_count
    memories.count
  end

  private

  def generate_token
    self.token ||= SecureRandom.urlsafe_base64(12)
  end
end
