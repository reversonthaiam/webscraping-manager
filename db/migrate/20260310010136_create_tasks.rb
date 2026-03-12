class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.string :title
      t.string :status
      t.string :url
      t.string :brand
      t.string :model
      t.decimal :price
      t.string :error_message
      t.datetime :completed_at
      t.integer :user_id
      t.string :user_email

      t.timestamps
    end
  end
end
