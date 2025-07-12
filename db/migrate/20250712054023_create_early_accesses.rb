class CreateEarlyAccesses < ActiveRecord::Migration[8.0]
  def change
    create_table :early_accesses do |t|
      t.string :email
      t.boolean :privacy_consent
      t.boolean :marketing_consent

      t.timestamps
    end
  end
end
