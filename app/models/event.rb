# == Schema Information
#
# Table name: events
#
#  id          :bigint           not null, primary key
#  description :text
#  image_url   :string
#  start_date  :datetime
#  title       :string
#  url         :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  billetto_id :string
#
# Indexes
#
#  index_events_on_billetto_id  (billetto_id) UNIQUE
#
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
