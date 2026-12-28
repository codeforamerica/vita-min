# pg_search writes each search term into the SQL text as a quoted literal. For
# Hub client and user search, those terms are names, emails and phone numbers,
# and pgaudit logs SQL text. This sends each term as a bind parameter instead,
# so the SQL (and pgaudit) only ever shows `$1`, `$2`, and so on.
#
# Overrides PgSearch::Features::TSearch#tsquery_for_term from pg_search 2.4.0.
# spec/initializers/pg_search_spec.rb checks the generated SQL, so a pg_search
# upgrade that changes this method will fail that spec.
module PgSearchBoundTerms
  private

  def tsquery_for_term(unsanitized_term)
    if options[:negation] && unsanitized_term.start_with?("!")
      unsanitized_term[0] = ""
      negated = true
    end

    sanitized_term = unsanitized_term.gsub(PgSearch::Features::TSearch::DISALLOWED_TSQUERY_CHARACTERS, " ")
    term_bind = Arel::Nodes::BindParam.new(
      ActiveRecord::Relation::QueryAttribute.new("pg_search_term", sanitized_term, ActiveRecord::Type::String.new)
    )
    term_node = normalize(Arel::Nodes::NamedFunction.new("CAST", [Arel::Nodes::As.new(term_bind, Arel.sql("text"))]))
    tsquery_expr = tsquery_expression(term_node, negated: negated, prefix: options[:prefix])

    Arel::Nodes::NamedFunction.new("to_tsquery", [dictionary, tsquery_expr])
  end
end

PgSearch::Features::TSearch.prepend(PgSearchBoundTerms)
