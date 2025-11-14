class CreateSecrets < ActiveRecord::Migration[7.0]
  def change
    create_table :secrets do |t|
      t.string :secret_name, null: false, default: ""
      t.string :secret_data, null: false, default: ""
      t.string :secret_description, null: false, default: "Default Secret Description"

      t.timestamps
    end
  end
end
