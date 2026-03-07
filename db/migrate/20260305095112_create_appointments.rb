class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments do |t|
      t.string :patient_name
      t.string :status
      t.datetime :scheduled_at

      t.timestamps
    end
  end
end
