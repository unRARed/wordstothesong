class FixSolidQueueBug < ActiveRecord::Migration[8.0]
  def change
    ApplicationRecord.connection.execute(
      "ALTER TABLE solid_queue_processes ALTER COLUMN name SET NOT NULL"
    )
  end
end
