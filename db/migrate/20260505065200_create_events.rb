class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :title
      t.datetime :start_date
      t.string :image_url
      t.text :description
      t.string :billetto_id

      t.timestamps
    end
  end
end
