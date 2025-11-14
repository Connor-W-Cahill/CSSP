class CreateGroups < ActiveRecord::Migration[7.0]
  def change
    create_table :groups do |t|
      t.string :name
      t.string :description, null: false, default: "Default Group Description"

      t.timestamps
    end
  end
end
