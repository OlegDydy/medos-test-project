class CreateTags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      t.string :name, null: false
      t.boolean :system, null: false, default: false

      t.timestamps
    end
    add_index :tags, :name, unique: true

    create_table :tags_tasks, id: false do |t|
      t.belongs_to :task, foreign_key: { on_delete: :cascade }
      t.belongs_to :tag, foreign_key: { on_delete: :cascade }
    end
  end
end
