class CreateInstance2Users < ActiveRecord::Migration[7.0]
  def change
    create_table :instance2_users do |t|
      t.string :user_email
      t.string :instance_id

      t.timestamps
    end
  end
end
