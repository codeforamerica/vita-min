require "rails_helper"
require_relative "../../../db/data/20261226000000_standardize_product_names_in_faqs"

describe "StandardizeProductNamesInFaqs" do
  let!(:faq_category) { create(:faq_category, name_en: "About File Myself", name_es: "Sobre File Myself") }
  let!(:faq_item) do
    create(
      :faq_item,
      faq_category: faq_category,
      question_en: "What is File Myself and how does it work?",
      question_es: "¿Qué es File Myself y cómo funciona?",
      answer_en: "<div>Choose File with Help or <a href=\"x\">File Myself</a>.</div>",
      answer_es: "<div><a href=\"x\">File Myself</a>, en español: Declarar por Cuenta Propia. La opción “Declarar con ayuda” y “File Myself” (Declarar por mi cuenta).</div>"
    )
  end
  let!(:untouched_item) { create(:faq_item, faq_category: faq_category, question_en: "What is SimpleFile?") }

  it "uses the official product names in English and Spanish" do
    StandardizeProductNamesInFaqs.new.up

    faq_item.reload
    expect(faq_item.question_en).to eq "What is FileMyself and how does it work?"
    expect(faq_item.question_es).to eq "¿Qué es FileMyself y cómo funciona?"
    expect(faq_item.answer_en.body.to_html).to include "Choose Assist or <a href=\"x\">FileMyself</a>."
    expect(faq_item.answer_es.body.to_html).to include "<a href=\"x\">FileMyself</a>. La opción “Assist” y “FileMyself”."
    expect(faq_category.reload.name_en).to eq "About FileMyself"
    expect(faq_category.name_es).to eq "Sobre FileMyself"
  end

  it "leaves items without old names alone" do
    expect { StandardizeProductNamesInFaqs.new.up }.not_to(change { untouched_item.reload.updated_at })
  end
end
