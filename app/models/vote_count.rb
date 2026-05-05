# == Schema Information
#
# Table name: vote_counts
#
#  id         :bigint           not null, primary key
#  downvotes  :integer
#  upvotes    :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  event_id   :string
#
class VoteCount < ApplicationRecord
end
