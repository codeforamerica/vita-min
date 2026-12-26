# frozen_string_literal: true

# Official product names are Assist, FileMyself and SimpleFile, in English and
# Spanish alike. Rewrite older spellings and Spanish translations in FAQ content.
class StandardizeProductNamesInFaqs < ActiveRecord::Migration[8.1]
  REPLACEMENTS = [
    [/File Myself,\s*en español:\s*Declarar por cuenta propia,/i, "FileMyself"],
    [/,\s*en español:\s*Declarar por cuenta propia\./i, "."],
    [/\s*\(Declarar por (mi|su) cuenta( propia)?\)/i, ""],
    [/,?\s*o Declarar por cuenta propia en inglés/i, ""],
    [/File Myself/i, "FileMyself"],
    [/File with Help/, "Assist"],
    [/Declarar con ayuda/i, "Assist"],
  ].freeze

  def up
    FaqItem.unscoped.find_each do |item|
      changes = {}
      %i[question_en question_es].each do |attr|
        value = item.public_send(attr)
        updated = standardize(value)
        changes[attr] = updated if updated != value
      end
      %i[answer_en answer_es].each do |attr|
        html = item.public_send(attr)&.body&.to_html
        updated = standardize(html)
        changes[attr] = updated if updated != html
      end
      item.update!(changes) if changes.any?
    end

    FaqCategory.unscoped.find_each do |category|
      changes = {}
      %i[name_en name_es].each do |attr|
        value = category.public_send(attr)
        updated = standardize(value)
        changes[attr] = updated if updated != value
      end
      %i[description_en description_es].each do |attr|
        value = category.public_send(attr)&.body&.to_html
        updated = standardize(value)
        changes[attr] = updated if updated != value
      end
      category.update!(changes) if changes.any?
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def standardize(text)
    return text if text.blank?

    REPLACEMENTS.reduce(text) { |result, (pattern, replacement)| result.gsub(pattern, replacement) }
  end
end
