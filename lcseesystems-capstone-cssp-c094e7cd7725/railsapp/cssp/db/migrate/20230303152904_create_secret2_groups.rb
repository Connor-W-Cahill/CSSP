class CreateSecret2Groups < ActiveRecord::Migration[7.0]
  def change
    create_table :secret2_groups do |t|
      t.references :secret, null: false, foreign_key: true
      t.references :group, null: false, foreign_key: true
      t.string :instructions, null: false, default: "Default Secret Instruction"

      t.timestamps
    end
  end
end
