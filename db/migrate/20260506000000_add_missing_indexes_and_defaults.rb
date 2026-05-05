class AddMissingIndexesAndDefaults < ActiveRecord::Migration[8.1]
  def change
    add_index :events, :billetto_id, unique: true unless index_exists?(:events, :billetto_id)
    add_index :vote_counts, :event_id, unique: true unless index_exists?(:vote_counts, :event_id)

    change_column_default :vote_counts, :upvotes, from: nil, to: 0
    change_column_default :vote_counts, :downvotes, from: nil, to: 0
  end
end
