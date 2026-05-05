class AddUrlToEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :events, :url, :string
  end
end
