class CreateShipments < ActiveRecord::Migration[8.1]
  def change
    create_table :shipments do |t|
      t.string :tracking_number
      t.string :carrier
      t.string :status

      t.timestamps
    end
    add_index :shipments, :tracking_number, unique: true
  end
end
