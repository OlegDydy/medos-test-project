class CreateMasterTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :master_tasks do |t|
      t.belongs_to :user, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :repeat, null: false, comment: ""
      t.string :schedule, array: true
      t.datetime :start_at, null: false
      t.datetime :close_at

      t.timestamps
    end

    create_table :master_tasks_tags, id: false do |t|
      t.belongs_to :master_task, foreign_key: { on_delete: :cascade }
      t.belongs_to :tag, foreign_key: { on_delete: :cascade }
    end

    change_table :tasks do |t|
      t.belongs_to :master_task, foreign_key: { on_delete: :nullify }
      reversible do |dir|
        dir.up { t.change :name, :string, null: true }
        dir.down { t.change :name, :string, null: false }
      end
    end
  end
end
