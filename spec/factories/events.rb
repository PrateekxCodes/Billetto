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
FactoryBot.define do
  factory :event do
    title { "MyString" }
    start_date { "2026-05-05 12:22:00" }
    image_url { "MyString" }
    description { "MyText" }
    billetto_id { "MyString" }
  end
end
