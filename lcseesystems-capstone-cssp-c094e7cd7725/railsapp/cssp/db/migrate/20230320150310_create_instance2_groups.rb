class CreateInstance2Groups < ActiveRecord::Migration[7.0]
  def change
    create_table :instance2_groups do |t|
      t.references :group, index: true, null: false, foreign_key: true
      t.string :instance_id, null: false

      t.timestamps
    end
  end
end
