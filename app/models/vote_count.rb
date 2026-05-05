# == Schema Information
#
# Table name: vote_counts
#
#  id         :bigint           not null, primary key
#  downvotes  :integer          default(0)
#  upvotes    :integer          default(0)
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  event_id   :string
#
# Indexes
#
#  index_vote_counts_on_event_id  (event_id) UNIQUE
#
class VoteCount < ApplicationRecord
end
