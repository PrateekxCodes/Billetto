class CreateVoteCounts < ActiveRecord::Migration[8.1]
  def change
    create_table :vote_counts do |t|
      t.string :event_id, null: false
      t.integer :upvotes, default: 0, null: false
      t.integer :downvotes, default: 0, null: false

      t.timestamps
    end
    add_index :vote_counts, :event_id, unique: true
  end
end
