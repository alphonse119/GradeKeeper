class CreateGrades < ActiveRecord::Migration[8.1]
  def change
    create_table :grades do |t|
      t.references :enrollment, null: false, foreign_key: true
      t.references :assessment, null: false, foreign_key: true
      t.integer :grade

      t.timestamps
    end
  end
end
