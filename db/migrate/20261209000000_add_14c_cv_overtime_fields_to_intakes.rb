class Add14cCvOvertimeFieldsToIntakes < ActiveRecord::Migration[8.1]
  def change
    add_column :intakes, :cv_qualified_overtime_cb, :integer, default: 0, null: false 
    add_column :intakes, :cv_qualified_overtime_count, :integer
  end
end
