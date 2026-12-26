# Captures the SQL statements (and their bind values) run inside a block.
#
# Used to check that a query sends values as bind parameters rather than
# writing them into the SQL text, which matters because pgaudit logs the SQL
# text but not bind values.
module SqlCaptureHelpers
  def capture_sql
    statements = []
    subscriber = ActiveSupport::Notifications.subscribe("sql.active_record") do |*, payload|
      statements << { sql: payload[:sql], binds: payload[:type_casted_binds] }
    end
    yield
    statements
  ensure
    ActiveSupport::Notifications.unsubscribe(subscriber)
  end
end
