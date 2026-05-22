class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.belongs_to :user, null: false, foreign_key: { on_delete: :restrict }
      t.string :name, null: false
      t.text :description
      t.integer :status, null: false, default: 0, comment: "0 - new, 1 - in process, 2 - complete, 3 - cancelled"
      t.datetime :date

      t.timestamps
    end
  end
end
