class CreateSecret2Amis < ActiveRecord::Migration[7.0]
  def change
    create_table :secret2_amis do |t|
      t.string :ami_id
      t.references :secret, index:true, null: false, foreign_key: true
      t.string :instructions, null: false, default: "Default Secret Instructions"

      t.timestamps
    end
  end
end
