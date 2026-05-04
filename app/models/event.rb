class Event < ApplicationRecord
  validates :title, :start_date, :billetto_id, presence: true
  validates :billetto_id, uniqueness: true
  validate :start_date_cannot_be_in_the_past

  private

  def start_date_cannot_be_in_the_past
    return if start_date.blank?

    if start_date < Time.current
      errors.add(:start_date, "can't be in the past")
    end
  end
end
