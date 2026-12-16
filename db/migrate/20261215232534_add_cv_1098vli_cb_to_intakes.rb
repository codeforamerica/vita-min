class AddCv1098vliCbToIntakes < ActiveRecord::Migration[8.1]
  def change
    add_column :intakes, :cv_1098vli_cb, :integer, default: 0, null: false
  end
end
