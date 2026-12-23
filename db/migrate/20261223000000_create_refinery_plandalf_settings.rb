class CreateRefineryPlandalfSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :refinery_plandalf_settings do |t|
      t.string :host, default: 'admin.plandalf.dev', null: false
      t.string :mode, default: 'live', null: false
      t.boolean :every, default: false, null: false
    end
  end
end
