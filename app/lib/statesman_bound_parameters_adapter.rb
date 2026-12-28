# Statesman's ActiveRecord adapter renders its "unset the previous most_recent
# transition" UPDATE with `to_sql`, which writes the parent ID and timestamp
# into the SQL text. pgaudit logs SQL text, so this subclass builds the same
# statement with bind parameters instead, and pgaudit logs `$1`/`$2`.
#
# Only the PostgreSQL path is changed. Statesman calls update_most_recents with
# a transition ID only under MySQL gap-lock protection, which we don't use, so
# that path falls back to the original implementation.
class StatesmanBoundParametersAdapter < Statesman::Adapters::ActiveRecord
  private

  def update_most_recents(most_recent_id = nil)
    return super if most_recent_id

    update = build_arel_manager(::Arel::UpdateManager, transition_class)
    update.table(transition_table)
    update.where(most_recent_transitions)
    update.set(build_most_recents_update_all_values)

    transition_class.connection.update(update, "#{transition_class.name} Update Most Recent")
  end

  def transitions_of_parent
    transition_table[parent_join_foreign_key.to_sym].eq(bind(parent_join_foreign_key, parent_model.id))
  end

  def updated_column_and_timestamp
    column, timestamp = super
    return nil if column.nil?

    [column, bind(column, timestamp)]
  end

  def bind(column, value)
    Arel::Nodes::BindParam.new(
      ActiveRecord::Relation::QueryAttribute.new(column.to_s, value, transition_class.type_for_attribute(column.to_s))
    )
  end
end
