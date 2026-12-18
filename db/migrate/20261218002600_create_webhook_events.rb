class CreateWebhookEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :webhook_events do |t|
      t.references :shipment, null: false, foreign_key: true
      t.string :event_id
      t.string :event_type
      t.jsonb :payload

      t.timestamps
    end
    add_index :webhook_events, :event_id, unique: true
  end
end
