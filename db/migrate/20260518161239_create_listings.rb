class CreateListings < ActiveRecord::Migration[8.0]
  def change
    create_table :listings do |t|
      t.string :title
      t.text :description
      t.decimal :price
      t.references :user, foreign_key: true
      t.references :category, foreign_key: true
      t.string :status

      t.timestamps
    end
  end
end
