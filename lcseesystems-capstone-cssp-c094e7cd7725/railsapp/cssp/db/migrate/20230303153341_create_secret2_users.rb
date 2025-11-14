class CreateSecret2Users < ActiveRecord::Migration[7.0]
  def change
    create_table :secret2_users do |t|
      t.references :user, null: false, foreign_key: true, index: true
      t.references :secret, null: false, foreign_key: true, index: true
      t.string :instructions, null: false, default: "Default Secret Instructions"

      t.timestamps
    end
  end
end
