# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_30_000000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "citext"
  enable_extension "pg_catalog.plpgsql"
  enable_extension "postgis"

  create_table "abandoned_pre_consent_intakes", force: :cascade do |t|
    t.bigint "client_id"
    t.datetime "created_at", null: false
    t.string "intake_type"
    t.string "referrer"
    t.string "source"
    t.integer "triage_filing_frequency"
    t.integer "triage_filing_status"
    t.integer "triage_income_level"
    t.integer "triage_vita_income_ineligible"
    t.datetime "updated_at", null: false
    t.string "visitor_id"
  end

  create_table "accepted_tax_return_analytics", force: :cascade do |t|
    t.bigint "advance_ctc_amount_cents"
    t.datetime "created_at", null: false
    t.bigint "ctc_amount_cents"
    t.bigint "eip1_and_eip2_amount_cents"
    t.bigint "eip3_amount_cents"
    t.bigint "eip3_amount_received_cents"
    t.bigint "eitc_amount_cents"
    t.bigint "outstanding_ctc_amount_cents"
    t.bigint "outstanding_eip3_amount_cents"
    t.bigint "tax_return_id"
    t.bigint "total_refund_amount_cents"
    t.datetime "updated_at", null: false
    t.index ["tax_return_id"], name: "index_accepted_tax_return_analytics_on_tax_return_id"
  end

  create_table "access_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "event_type", null: false
    t.inet "ip_address"
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.datetime "updated_at", null: false
    t.string "user_agent", null: false
    t.bigint "user_id", null: false
    t.index ["record_type", "record_id"], name: "index_access_logs_on_record_type_and_record_id"
    t.index ["user_id"], name: "index_access_logs_on_user_id"
  end

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", precision: nil, null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "addresses", force: :cascade do |t|
    t.string "city"
    t.datetime "created_at", null: false
    t.bigint "record_id"
    t.string "record_type"
    t.boolean "skip_usps_validation", default: false
    t.string "state"
    t.string "street_address"
    t.string "street_address2"
    t.datetime "updated_at", null: false
    t.string "urbanization"
    t.string "zip_code"
    t.index ["record_type", "record_id"], name: "index_addresses_on_record_type_and_record_id"
  end

  create_table "admin_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "engineer"
    t.boolean "state_file", default: false, null: false
    t.datetime "updated_at", null: false
  end

  create_table "admin_toggles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.json "value"
    t.index ["user_id"], name: "index_admin_toggles_on_user_id"
  end

  create_table "analytics_events", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.string "event_type"
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_analytics_events_on_client_id"
    t.index ["event_type", "client_id"], name: "index_analytics_events_on_event_type_and_client_id"
  end

  create_table "anonymized_diy_intake_csv_extracts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "record_count"
    t.datetime "run_at", precision: nil
    t.datetime "updated_at", null: false
  end

  create_table "anonymized_intake_csv_extracts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "record_count"
    t.datetime "run_at", precision: nil
    t.datetime "updated_at", null: false
  end

  create_table "archived_bank_accounts_2021", force: :cascade do |t|
    t.text "account_number"
    t.integer "account_type"
    t.bigint "archived_intakes_2021_id"
    t.string "bank_name"
    t.datetime "created_at", null: false
    t.string "hashed_account_number"
    t.string "hashed_routing_number"
    t.string "routing_number"
    t.datetime "updated_at", null: false
    t.index ["archived_intakes_2021_id"], name: "index_archived_bank_accounts_2021_on_archived_intakes_2021_id"
    t.index ["hashed_account_number"], name: "index_archived_bank_accounts_2021_on_hashed_account_number"
    t.index ["hashed_routing_number"], name: "index_archived_bank_accounts_2021_on_hashed_routing_number"
  end

  create_table "archived_dependents_2021", force: :cascade do |t|
    t.bigint "archived_intakes_2021_id", null: false
    t.date "birth_date", null: false
    t.integer "born_in_2020", default: 0, null: false
    t.integer "cant_be_claimed_by_other", default: 0, null: false
    t.integer "claim_anyway", default: 0, null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "creation_token"
    t.integer "disabled", default: 0, null: false
    t.integer "filed_joint_return", default: 0, null: false
    t.string "first_name"
    t.integer "full_time_student", default: 0, null: false
    t.integer "has_ip_pin", default: 0, null: false
    t.text "ip_pin"
    t.string "last_name"
    t.integer "lived_with_more_than_six_months", default: 0, null: false
    t.integer "meets_misc_qualifying_relative_requirements", default: 0, null: false
    t.string "middle_initial"
    t.integer "months_in_home"
    t.integer "no_ssn_atin", default: 0, null: false
    t.integer "north_american_resident", default: 0, null: false
    t.integer "on_visa", default: 0, null: false
    t.integer "passed_away_2020", default: 0, null: false
    t.integer "permanent_residence_with_client", default: 0, null: false
    t.integer "permanently_totally_disabled", default: 0, null: false
    t.integer "placed_for_adoption", default: 0, null: false
    t.integer "provided_over_half_own_support", default: 0, null: false
    t.string "relationship"
    t.datetime "soft_deleted_at", precision: nil
    t.text "ssn"
    t.string "suffix"
    t.integer "tin_type"
    t.datetime "updated_at", precision: nil, null: false
    t.integer "was_married", default: 0, null: false
    t.integer "was_student", default: 0, null: false
    t.index ["archived_intakes_2021_id"], name: "index_archived_dependents_2021_on_archived_intakes_2021_id"
    t.index ["creation_token"], name: "index_archived_dependents_2021_on_creation_token"
  end

  create_table "archived_intakes_2021", force: :cascade do |t|
    t.string "additional_info"
    t.integer "adopted_child", default: 0, null: false
    t.integer "already_applied_for_stimulus", default: 0, null: false
    t.integer "already_filed", default: 0, null: false
    t.integer "balance_pay_from_bank", default: 0, null: false
    t.text "bank_account_number"
    t.integer "bank_account_type", default: 0, null: false
    t.string "bank_name"
    t.string "bank_routing_number"
    t.integer "bought_energy_efficient_items"
    t.integer "bought_health_insurance", default: 0, null: false
    t.integer "cannot_claim_me_as_a_dependent", default: 0, null: false
    t.string "canonical_email_address"
    t.string "city"
    t.integer "claim_owed_stimulus_money", default: 0, null: false
    t.integer "claimed_by_another", default: 0, null: false
    t.bigint "client_id"
    t.datetime "completed_at", precision: nil
    t.datetime "completed_yes_no_questions_at", precision: nil
    t.integer "consented_to_legal", default: 0, null: false
    t.boolean "continued_at_capacity", default: false
    t.datetime "created_at", precision: nil
    t.string "current_step"
    t.integer "demographic_disability", default: 0, null: false
    t.integer "demographic_english_conversation", default: 0, null: false
    t.integer "demographic_english_reading", default: 0, null: false
    t.boolean "demographic_primary_american_indian_alaska_native"
    t.boolean "demographic_primary_asian"
    t.boolean "demographic_primary_black_african_american"
    t.integer "demographic_primary_ethnicity", default: 0, null: false
    t.boolean "demographic_primary_native_hawaiian_pacific_islander"
    t.boolean "demographic_primary_prefer_not_to_answer_race"
    t.boolean "demographic_primary_white"
    t.integer "demographic_questions_opt_in", default: 0, null: false
    t.boolean "demographic_spouse_american_indian_alaska_native"
    t.boolean "demographic_spouse_asian"
    t.boolean "demographic_spouse_black_african_american"
    t.integer "demographic_spouse_ethnicity", default: 0, null: false
    t.boolean "demographic_spouse_native_hawaiian_pacific_islander"
    t.boolean "demographic_spouse_prefer_not_to_answer_race"
    t.boolean "demographic_spouse_white"
    t.integer "demographic_veteran", default: 0, null: false
    t.integer "divorced", default: 0, null: false
    t.string "divorced_year"
    t.integer "eip1_amount_received"
    t.integer "eip1_and_2_amount_received_confidence"
    t.integer "eip1_entry_method", default: 0, null: false
    t.integer "eip2_amount_received"
    t.integer "eip2_entry_method", default: 0, null: false
    t.boolean "eip_only"
    t.citext "email_address"
    t.datetime "email_address_verified_at", precision: nil
    t.string "email_domain"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.integer "ever_married", default: 0, null: false
    t.integer "ever_owned_home", default: 0, null: false
    t.string "feedback"
    t.integer "feeling_about_taxes", default: 0, null: false
    t.integer "filed_2020", default: 0, null: false
    t.integer "filed_prior_tax_year", default: 0, null: false
    t.integer "filing_for_stimulus", default: 0, null: false
    t.integer "filing_joint", default: 0, null: false
    t.string "final_info"
    t.integer "had_asset_sale_income", default: 0, null: false
    t.integer "had_debt_forgiven", default: 0, null: false
    t.integer "had_dependents", default: 0, null: false
    t.integer "had_disability", default: 0, null: false
    t.integer "had_disability_income", default: 0, null: false
    t.integer "had_disaster_loss", default: 0, null: false
    t.integer "had_farm_income", default: 0, null: false
    t.integer "had_gambling_income", default: 0, null: false
    t.integer "had_hsa", default: 0, null: false
    t.integer "had_interest_income", default: 0, null: false
    t.integer "had_local_tax_refund", default: 0, null: false
    t.integer "had_other_income", default: 0, null: false
    t.integer "had_rental_income", default: 0, null: false
    t.integer "had_retirement_income", default: 0, null: false
    t.integer "had_self_employment_income", default: 0, null: false
    t.integer "had_social_security_income", default: 0, null: false
    t.integer "had_social_security_or_retirement", default: 0, null: false
    t.integer "had_student_in_family", default: 0, null: false
    t.integer "had_tax_credit_disallowed", default: 0, null: false
    t.integer "had_tips", default: 0, null: false
    t.integer "had_unemployment_income", default: 0, null: false
    t.integer "had_wages", default: 0, null: false
    t.integer "has_primary_ip_pin", default: 0, null: false
    t.integer "has_spouse_ip_pin", default: 0, null: false
    t.string "hashed_primary_ssn"
    t.integer "income_over_limit", default: 0, null: false
    t.string "interview_timing_preference"
    t.integer "issued_identity_pin", default: 0, null: false
    t.integer "job_count"
    t.integer "lived_with_spouse", default: 0, null: false
    t.string "locale"
    t.integer "made_estimated_tax_payments", default: 0, null: false
    t.integer "married", default: 0, null: false
    t.integer "multiple_states", default: 0, null: false
    t.boolean "navigator_has_verified_client_identity"
    t.string "navigator_name"
    t.integer "needs_help_2016", default: 0, null: false
    t.integer "needs_help_2017", default: 0, null: false
    t.integer "needs_help_2018", default: 0, null: false
    t.integer "needs_help_2019", default: 0, null: false
    t.integer "needs_help_2020", default: 0, null: false
    t.datetime "needs_to_flush_searchable_data_set_at", precision: nil
    t.integer "no_eligibility_checks_apply", default: 0, null: false
    t.integer "no_ssn", default: 0, null: false
    t.string "other_income_types"
    t.integer "paid_alimony", default: 0, null: false
    t.integer "paid_charitable_contributions", default: 0, null: false
    t.integer "paid_dependent_care", default: 0, null: false
    t.integer "paid_local_tax", default: 0, null: false
    t.integer "paid_medical_expenses", default: 0, null: false
    t.integer "paid_mortgage_interest", default: 0, null: false
    t.integer "paid_retirement_contributions", default: 0, null: false
    t.integer "paid_school_supplies", default: 0, null: false
    t.integer "paid_student_loan_interest", default: 0, null: false
    t.string "phone_number"
    t.integer "phone_number_can_receive_texts", default: 0, null: false
    t.string "preferred_interview_language"
    t.string "preferred_name"
    t.integer "primary_active_armed_forces", default: 0, null: false
    t.date "primary_birth_date"
    t.integer "primary_consented_to_service", default: 0, null: false
    t.datetime "primary_consented_to_service_at", precision: nil
    t.inet "primary_consented_to_service_ip"
    t.string "primary_first_name"
    t.text "primary_ip_pin"
    t.text "primary_last_four_ssn"
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.integer "primary_prior_year_agi_amount"
    t.string "primary_prior_year_signature_pin"
    t.text "primary_signature_pin"
    t.datetime "primary_signature_pin_at", precision: nil
    t.text "primary_ssn"
    t.string "primary_suffix"
    t.integer "primary_tin_type"
    t.integer "received_alimony", default: 0, null: false
    t.integer "received_homebuyer_credit", default: 0, null: false
    t.integer "received_irs_letter", default: 0, null: false
    t.integer "received_stimulus_payment", default: 0, null: false
    t.string "referrer"
    t.integer "refund_payment_method", default: 0, null: false
    t.integer "reported_asset_sale_loss", default: 0, null: false
    t.integer "reported_self_employment_loss", default: 0, null: false
    t.string "requested_docs_token"
    t.datetime "requested_docs_token_created_at", precision: nil
    t.datetime "routed_at", precision: nil
    t.string "routing_criteria"
    t.string "routing_value"
    t.integer "satisfaction_face", default: 0, null: false
    t.integer "savings_purchase_bond", default: 0, null: false
    t.integer "savings_split_refund", default: 0, null: false
    t.tsvector "searchable_data"
    t.integer "separated", default: 0, null: false
    t.string "separated_year"
    t.integer "signature_method", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "sms_phone_number"
    t.datetime "sms_phone_number_verified_at", precision: nil
    t.integer "sold_a_home", default: 0, null: false
    t.integer "sold_assets", default: 0, null: false
    t.string "source"
    t.integer "spouse_active_armed_forces", default: 0
    t.string "spouse_auth_token"
    t.date "spouse_birth_date"
    t.integer "spouse_can_be_claimed_as_dependent", default: 0
    t.integer "spouse_consented_to_service", default: 0, null: false
    t.datetime "spouse_consented_to_service_at", precision: nil
    t.inet "spouse_consented_to_service_ip"
    t.citext "spouse_email_address"
    t.integer "spouse_filed_prior_tax_year", default: 0, null: false
    t.string "spouse_first_name"
    t.integer "spouse_had_disability", default: 0, null: false
    t.text "spouse_ip_pin"
    t.integer "spouse_issued_identity_pin", default: 0, null: false
    t.text "spouse_last_four_ssn"
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.integer "spouse_prior_year_agi_amount"
    t.string "spouse_prior_year_signature_pin"
    t.text "spouse_signature_pin"
    t.datetime "spouse_signature_pin_at", precision: nil
    t.text "spouse_ssn"
    t.string "spouse_suffix"
    t.integer "spouse_tin_type"
    t.integer "spouse_was_blind", default: 0, null: false
    t.integer "spouse_was_full_time_student", default: 0, null: false
    t.integer "spouse_was_on_visa", default: 0, null: false
    t.string "state"
    t.string "state_of_residence"
    t.string "street_address"
    t.string "street_address2"
    t.string "timezone"
    t.string "type"
    t.datetime "updated_at", precision: nil
    t.boolean "use_primary_name_for_name_control", default: false
    t.boolean "viewed_at_capacity", default: false
    t.string "visitor_id"
    t.bigint "vita_partner_id"
    t.string "vita_partner_name"
    t.integer "wants_to_itemize", default: 0, null: false
    t.integer "was_blind", default: 0, null: false
    t.integer "was_full_time_student", default: 0, null: false
    t.integer "was_on_visa", default: 0, null: false
    t.integer "widowed", default: 0, null: false
    t.string "widowed_year"
    t.boolean "with_drivers_license_photo_id", default: false
    t.boolean "with_general_navigator", default: false
    t.boolean "with_incarcerated_navigator", default: false
    t.boolean "with_itin_taxpayer_id", default: false
    t.boolean "with_limited_english_navigator", default: false
    t.boolean "with_other_state_photo_id", default: false
    t.boolean "with_passport_photo_id", default: false
    t.boolean "with_social_security_taxpayer_id", default: false
    t.boolean "with_unhoused_navigator", default: false
    t.boolean "with_vita_approved_photo_id", default: false
    t.boolean "with_vita_approved_taxpayer_id", default: false
    t.string "zip_code"
    t.index ["canonical_email_address"], name: "index_arcint_2021_on_canonical_email_address"
    t.index ["client_id"], name: "index_arcint_2021_on_client_id"
    t.index ["completed_at"], name: "index_arcint_2021_on_completed_at", where: "(completed_at IS NOT NULL)"
    t.index ["email_address"], name: "index_arcint_2021_on_email_address"
    t.index ["email_domain"], name: "index_arcint_2021_on_email_domain"
    t.index ["needs_to_flush_searchable_data_set_at"], name: "index_arcint_2021_on_needs_to_flush_searchable_data_set_at", where: "(needs_to_flush_searchable_data_set_at IS NOT NULL)"
    t.index ["phone_number"], name: "index_arcint_2021_on_phone_number"
    t.index ["primary_birth_date", "primary_first_name", "primary_last_name"], name: "index_arcint_2021_on_probable_previous_year_intake_fields"
    t.index ["searchable_data"], name: "index_arcint_2021_on_searchable_data", using: :gin
    t.index ["sms_phone_number"], name: "index_arcint_2021_on_sms_phone_number"
    t.index ["spouse_email_address"], name: "index_arcint_2021_on_spouse_email_address"
    t.index ["type"], name: "index_arcint_2021_on_type"
    t.index ["vita_partner_id"], name: "index_arcint_2021_on_vita_partner_id"
  end

  create_table "az321_contributions", force: :cascade do |t|
    t.decimal "amount", precision: 12, scale: 2
    t.string "charity_code"
    t.string "charity_name"
    t.datetime "created_at", null: false
    t.date "date_of_contribution"
    t.bigint "state_file_az_intake_id"
    t.datetime "updated_at", null: false
    t.index ["state_file_az_intake_id"], name: "index_az321_contributions_on_state_file_az_intake_id"
  end

  create_table "az322_contributions", force: :cascade do |t|
    t.decimal "amount", precision: 12, scale: 2
    t.datetime "created_at", null: false
    t.string "ctds_code"
    t.date "date_of_contribution"
    t.string "district_name"
    t.string "school_name"
    t.bigint "state_file_az_intake_id"
    t.datetime "updated_at", null: false
    t.index ["state_file_az_intake_id"], name: "index_az322_contributions_on_state_file_az_intake_id"
  end

  create_table "bank_accounts", force: :cascade do |t|
    t.text "account_number"
    t.integer "account_type"
    t.string "bank_name"
    t.datetime "created_at", null: false
    t.string "hashed_account_number"
    t.bigint "intake_id"
    t.string "routing_number"
    t.datetime "updated_at", null: false
    t.index ["hashed_account_number"], name: "index_bank_accounts_on_hashed_account_number"
    t.index ["intake_id"], name: "index_bank_accounts_on_intake_id"
    t.index ["routing_number"], name: "index_bank_accounts_on_routing_number"
  end

  create_table "bulk_action_notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "task_type", null: false
    t.bigint "tax_return_selection_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tax_return_selection_id"], name: "index_bulk_action_notifications_on_tax_return_selection_id"
  end

  create_table "bulk_client_flag_updates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled", null: false
    t.bigint "tax_return_selection_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tax_return_selection_id"], name: "index_bulk_client_flag_updates_on_tax_return_selection_id"
  end

  create_table "bulk_client_message_outgoing_emails", force: :cascade do |t|
    t.bigint "bulk_client_message_id", null: false
    t.datetime "created_at", null: false
    t.bigint "outgoing_email_id", null: false
    t.datetime "updated_at", null: false
    t.index ["bulk_client_message_id"], name: "index_bcmoe_on_bulk_client_message_id"
    t.index ["outgoing_email_id"], name: "index_bcmoe_on_outgoing_email_id"
  end

  create_table "bulk_client_message_outgoing_text_messages", force: :cascade do |t|
    t.bigint "bulk_client_message_id", null: false
    t.datetime "created_at", null: false
    t.bigint "outgoing_text_message_id", null: false
    t.datetime "updated_at", null: false
    t.index ["bulk_client_message_id"], name: "index_bcmotm_on_bulk_client_message_id"
    t.index ["outgoing_text_message_id"], name: "index_bcmotm_on_outgoing_text_message_id"
  end

  create_table "bulk_client_messages", force: :cascade do |t|
    t.jsonb "cached_data", default: {}
    t.datetime "created_at", null: false
    t.string "send_only"
    t.bigint "tax_return_selection_id"
    t.datetime "updated_at", null: false
    t.index ["tax_return_selection_id"], name: "index_bcm_on_tax_return_selection_id"
  end

  create_table "bulk_client_notes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "tax_return_selection_id"
    t.datetime "updated_at", null: false
    t.index ["tax_return_selection_id"], name: "index_bcn_on_tax_return_selection_id"
  end

  create_table "bulk_client_organization_updates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "tax_return_selection_id"
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["tax_return_selection_id"], name: "index_bcou_on_tax_return_selection_id"
    t.index ["vita_partner_id"], name: "index_bulk_client_organization_updates_on_vita_partner_id"
  end

  create_table "bulk_message_csvs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "status"
    t.bigint "tax_return_selection_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["tax_return_selection_id"], name: "index_bulk_message_csvs_on_tax_return_selection_id"
    t.index ["user_id"], name: "index_bulk_message_csvs_on_user_id"
  end

  create_table "bulk_signup_message_outgoing_message_statuses", force: :cascade do |t|
    t.bigint "bulk_signup_message_id", null: false
    t.bigint "outgoing_message_status_id", null: false
    t.index ["bulk_signup_message_id"], name: "index_bsmoms_on_bulk_signup_messages_id"
    t.index ["outgoing_message_status_id"], name: "index_bsmoms_on_outgoing_message_statuses_id"
  end

  create_table "bulk_signup_messages", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "message", null: false
    t.integer "message_type", null: false
    t.bigint "signup_selection_id", null: false
    t.text "subject"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["signup_selection_id"], name: "index_bulk_signup_messages_on_signup_selection_id"
    t.index ["user_id"], name: "index_bulk_signup_messages_on_user_id"
  end

  create_table "bulk_tax_return_updates", force: :cascade do |t|
    t.bigint "assigned_user_id"
    t.datetime "created_at", null: false
    t.json "data"
    t.string "state"
    t.integer "status"
    t.bigint "tax_return_selection_id", null: false
    t.datetime "updated_at", null: false
    t.index ["assigned_user_id"], name: "index_btru_on_assigned_user_id"
    t.index ["tax_return_selection_id"], name: "index_btru_on_tax_return_selection_id"
  end

  create_table "campaign_contacts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "diy_intake_ids", default: [], array: true
    t.citext "email_address"
    t.boolean "email_notification_opt_in", default: false
    t.datetime "email_unsubscribed_at"
    t.string "first_name"
    t.bigint "gyr_intake_ids", default: [], array: true
    t.string "last_name"
    t.datetime "latest_diy_intake_at"
    t.datetime "latest_gyr_intake_at"
    t.datetime "latest_signup_at"
    t.string "locale"
    t.bigint "sign_up_ids", default: [], array: true
    t.boolean "sms_notification_opt_in", default: false
    t.string "sms_phone_number"
    t.datetime "sms_unsubscribed_at"
    t.jsonb "state_file_intake_refs", default: [], null: false
    t.integer "suppressed_for_gyr_product_year"
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_campaign_contacts_on_email_address", unique: true, where: "(email_address IS NOT NULL)"
    t.index ["email_notification_opt_in"], name: "index_campaign_contacts_on_email_notification_opt_in"
    t.index ["first_name", "last_name"], name: "index_campaign_contacts_on_first_name_and_last_name"
    t.index ["gyr_intake_ids"], name: "index_campaign_contacts_on_gyr_intake_ids", using: :gin
    t.index ["latest_gyr_intake_at"], name: "index_campaign_contacts_on_latest_gyr_intake_at"
    t.index ["latest_signup_at"], name: "index_campaign_contacts_on_latest_signup_at"
    t.index ["sign_up_ids"], name: "index_campaign_contacts_on_sign_up_ids", using: :gin
    t.index ["sms_notification_opt_in"], name: "index_campaign_contacts_on_sms_notification_opt_in"
    t.index ["sms_phone_number"], name: "index_campaign_contacts_on_sms_phone_number"
    t.index ["state_file_intake_refs"], name: "index_campaign_contacts_on_state_file_intake_refs", using: :gin
    t.index ["suppressed_for_gyr_product_year"], name: "index_campaign_contacts_on_gyr_suppression"
  end

  create_table "campaign_emails", force: :cascade do |t|
    t.bigint "campaign_contact_id", null: false
    t.datetime "created_at", null: false
    t.string "error_code"
    t.jsonb "event_data"
    t.string "from_email"
    t.string "mailgun_message_id"
    t.string "mailgun_status", default: "created", null: false
    t.string "message_name"
    t.datetime "scheduled_send_at"
    t.datetime "sent_at"
    t.text "subject"
    t.string "to_email"
    t.datetime "updated_at", null: false
    t.index "lower(split_part((to_email)::text, '@'::text, 2))", name: "idx_campaign_emails_on_domain"
    t.index ["campaign_contact_id", "message_name"], name: "index_campaign_emails_on_contact_id_and_message_name"
    t.index ["campaign_contact_id"], name: "index_campaign_emails_on_campaign_contact_id"
    t.index ["mailgun_message_id"], name: "index_campaign_emails_on_mailgun_message_id", unique: true
  end

  create_table "campaign_sms", force: :cascade do |t|
    t.text "body", null: false
    t.bigint "campaign_contact_id", null: false
    t.datetime "created_at", null: false
    t.string "error_code"
    t.jsonb "event_data"
    t.string "message_name", null: false
    t.datetime "scheduled_send_at"
    t.datetime "sent_at"
    t.string "to_phone_number", null: false
    t.string "twilio_sid"
    t.string "twilio_status"
    t.datetime "updated_at", null: false
    t.index ["campaign_contact_id"], name: "index_campaign_sms_on_campaign_contact_id"
    t.index ["message_name", "to_phone_number"], name: "index_campaign_sms_on_message_name_and_to_phone_number", unique: true
    t.index ["twilio_sid"], name: "index_campaign_sms_on_twilio_sid", unique: true
  end

  create_table "client_interactions", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.integer "interaction_type", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_client_interactions_on_client_id"
  end

  create_table "client_success_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "clients", force: :cascade do |t|
    t.datetime "attention_needed_since", precision: nil
    t.datetime "completion_survey_sent_at", precision: nil
    t.datetime "consented_to_service_at"
    t.datetime "created_at", null: false
    t.datetime "ctc_experience_survey_sent_at", precision: nil
    t.integer "ctc_experience_survey_variant"
    t.datetime "current_sign_in_at", precision: nil
    t.inet "current_sign_in_ip"
    t.integer "experience_survey", default: 0, null: false
    t.integer "failed_attempts", default: 0, null: false
    t.integer "filterable_number_of_required_documents", default: 3
    t.integer "filterable_number_of_required_documents_uploaded", default: 0
    t.decimal "filterable_percentage_of_required_documents_uploaded", precision: 5, scale: 2, default: "0.0"
    t.integer "filterable_product_year"
    t.jsonb "filterable_tax_return_properties"
    t.datetime "first_unanswered_incoming_interaction_at", precision: nil
    t.datetime "flagged_at", precision: nil
    t.datetime "identity_verification_denied_at", precision: nil
    t.datetime "identity_verified_at", precision: nil
    t.datetime "in_progress_survey_sent_at", precision: nil
    t.datetime "last_13614c_update_at", precision: nil
    t.datetime "last_incoming_interaction_at", precision: nil
    t.datetime "last_internal_or_outgoing_interaction_at", precision: nil
    t.datetime "last_outgoing_communication_at", precision: nil
    t.datetime "last_seen_at", precision: nil
    t.datetime "last_sign_in_at", precision: nil
    t.inet "last_sign_in_ip"
    t.datetime "locked_at", precision: nil
    t.datetime "login_requested_at", precision: nil
    t.string "login_token"
    t.jsonb "message_tracker", default: {}
    t.datetime "needs_to_flush_filterable_properties_set_at"
    t.integer "previous_sessions_active_seconds"
    t.datetime "restricted_at", precision: nil
    t.integer "routing_method"
    t.integer "sign_in_count", default: 0, null: false
    t.integer "still_needs_help", default: 0, null: false
    t.datetime "triggered_still_needs_help_at", precision: nil
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id"
    t.index ["consented_to_service_at"], name: "index_clients_on_consented_to_service_at"
    t.index ["filterable_product_year", "filterable_percentage_of_required_documents_uploaded"], name: "index_clients_on_fpy_and_required_docs_uploaded", where: "(consented_to_service_at IS NOT NULL)"
    t.index ["filterable_product_year", "first_unanswered_incoming_interaction_at"], name: "index_clients_on_fpy_and_first_uii_at", where: "(consented_to_service_at IS NOT NULL)"
    t.index ["filterable_product_year", "in_progress_survey_sent_at"], name: "index_clients_on_fpy_and_in_progress_survey_sent_at", where: "(consented_to_service_at IS NOT NULL)"
    t.index ["filterable_product_year", "last_outgoing_communication_at"], name: "index_clients_on_fpy_and_last_outgoing_communication_at", where: "(consented_to_service_at IS NOT NULL)"
    t.index ["filterable_product_year", "updated_at"], name: "index_clients_on_fpy_and_updated_at", where: "(consented_to_service_at IS NOT NULL)"
    t.index ["filterable_tax_return_properties"], name: "index_clients_on_filterable_tax_return_properties", using: :gin
    t.index ["in_progress_survey_sent_at"], name: "index_clients_on_in_progress_survey_sent_at"
    t.index ["last_outgoing_communication_at"], name: "index_clients_on_last_outgoing_communication_at"
    t.index ["login_token"], name: "index_clients_on_login_token"
    t.index ["needs_to_flush_filterable_properties_set_at"], name: "index_clients_on_needs_to_flush_filterable_properties_set_at"
    t.index ["vita_partner_id"], name: "index_clients_on_vita_partner_id"
  end

  create_table "coalition_lead_roles", force: :cascade do |t|
    t.bigint "coalition_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["coalition_id"], name: "index_coalition_lead_roles_on_coalition_id"
  end

  create_table "coalitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.citext "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_coalitions_on_name", unique: true
  end

  create_table "consents", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.datetime "disclose_consented_at", precision: nil
    t.datetime "global_carryforward_consented_at", precision: nil
    t.inet "ip"
    t.datetime "relational_efin_consented_at", precision: nil
    t.datetime "updated_at", null: false
    t.datetime "use_consented_at", precision: nil
    t.string "user_agent"
    t.index ["client_id"], name: "index_consents_on_client_id"
  end

  create_table "ctc_signups", force: :cascade do |t|
    t.datetime "beta_email_sent_at", precision: nil
    t.datetime "created_at", null: false
    t.string "email_address"
    t.datetime "launch_announcement_sent_at", precision: nil
    t.string "name"
    t.string "phone_number"
    t.datetime "updated_at", null: false
  end

  create_table "data_migrations", primary_key: "version", id: :string, force: :cascade do |t|
  end

  create_table "delayed_jobs", force: :cascade do |t|
    t.string "active_job_id"
    t.integer "attempts", default: 0, null: false
    t.datetime "created_at", precision: nil
    t.datetime "failed_at", precision: nil
    t.text "handler", null: false
    t.string "job_class"
    t.bigint "job_object_id"
    t.text "last_error"
    t.datetime "locked_at", precision: nil
    t.string "locked_by"
    t.integer "priority", default: 0, null: false
    t.string "queue"
    t.datetime "run_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["active_job_id"], name: "index_delayed_jobs_on_active_job_id"
    t.index ["job_class", "job_object_id"], name: "index_delayed_jobs_on_job_class_and_job_object_id"
    t.index ["priority", "run_at"], name: "delayed_jobs_priority"
  end

  create_table "dependents", force: :cascade do |t|
    t.integer "below_qualifying_relative_income_requirement", default: 0
    t.date "birth_date", null: false
    t.integer "cant_be_claimed_by_other", default: 0, null: false
    t.integer "claim_anyway", default: 0, null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "creation_token"
    t.integer "disabled", default: 0, null: false
    t.integer "filed_joint_return", default: 0, null: false
    t.integer "filer_provided_over_half_housing_support", default: 0, null: false
    t.integer "filer_provided_over_half_support", default: 0
    t.string "first_name"
    t.integer "full_time_student", default: 0, null: false
    t.integer "has_ip_pin", default: 0, null: false
    t.string "hashed_ssn"
    t.bigint "intake_id", null: false
    t.text "ip_pin"
    t.string "last_name"
    t.integer "lived_with_more_than_six_months", default: 0, null: false
    t.integer "meets_misc_qualifying_relative_requirements", default: 0, null: false
    t.string "middle_initial"
    t.integer "months_in_home"
    t.integer "no_ssn_atin", default: 0, null: false
    t.integer "north_american_resident", default: 0, null: false
    t.integer "on_visa", default: 0, null: false
    t.integer "permanent_residence_with_client", default: 0, null: false
    t.integer "permanently_totally_disabled", default: 0, null: false
    t.integer "provided_over_half_own_support", default: 0, null: false
    t.string "relationship"
    t.integer "residence_exception_adoption", default: 0, null: false
    t.integer "residence_exception_born", default: 0, null: false
    t.integer "residence_exception_passed_away", default: 0, null: false
    t.integer "residence_lived_with_all_year", default: 0
    t.datetime "soft_deleted_at", precision: nil
    t.text "ssn"
    t.string "suffix"
    t.integer "tin_type"
    t.datetime "updated_at", precision: nil, null: false
    t.integer "us_citizen", default: 0, null: false
    t.integer "was_married", default: 0, null: false
    t.integer "was_student", default: 0, null: false
    t.index ["creation_token"], name: "index_dependents_on_creation_token"
    t.index ["intake_id"], name: "index_dependents_on_intake_id"
  end

  create_table "devise_invitations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "invitation_accepted_at"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.string "invitation_token"
    t.bigint "invitable_id"
    t.string "invitable_type"
    t.json "invite_key", default: {}, null: false
    t.string "invite_key_digest", null: false
    t.bigint "invited_by_id"
    t.string "invited_by_type"
    t.datetime "resource_created_at"
    t.datetime "revoked_at"
    t.datetime "superseded_at"
    t.string "superseded_reason"
    t.datetime "updated_at", null: false
    t.index ["invitable_type", "invitable_id"], name: "index_devise_invitations_on_invitable"
    t.index ["invitable_type", "invite_key_digest"], name: "index_devise_invitations_on_type_and_invite_key"
    t.index ["invitation_token"], name: "index_devise_invitations_on_invitation_token", unique: true
    t.index ["invited_by_type", "invited_by_id"], name: "index_devise_invitations_on_invited_by"
  end

  create_table "df_data_import_errors", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "message"
    t.bigint "state_file_intake_id"
    t.string "state_file_intake_type"
    t.datetime "updated_at", null: false
    t.index ["state_file_intake_type", "state_file_intake_id"], name: "index_df_data_import_errors_on_state_file_intake"
  end

  create_table "diy_intakes", force: :cascade do |t|
    t.datetime "clicked_chat_with_us_at"
    t.datetime "created_at", null: false
    t.string "email_address"
    t.integer "email_notification_opt_in", default: 0
    t.integer "filing_frequency", default: 0
    t.string "locale"
    t.string "preferred_first_name"
    t.integer "received_1099", default: 0, null: false
    t.string "referrer"
    t.integer "sms_notification_opt_in", default: 0
    t.string "sms_phone_number"
    t.string "source"
    t.string "state_of_residence"
    t.string "token"
    t.datetime "updated_at", null: false
    t.string "visitor_id"
    t.string "zip_code"
    t.string "hashed_email"
    t.index ["hashed_email"], name: "index_diy_intakes_on_hashed_email"
  end

  create_table "doc_assessment_feedbacks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "doc_assessment_id", null: false
    t.integer "feedback", default: 0, null: false
    t.text "feedback_notes"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["doc_assessment_id"], name: "index_doc_assessment_feedbacks_on_doc_assessment_id"
    t.index ["user_id"], name: "index_doc_assessment_feedbacks_on_user_id"
  end

  create_table "doc_assessment_reviews", force: :cascade do |t|
    t.bigint "doc_assessment_id", null: false
    t.bigint "user_id", null: false
    t.string "previous_document_type", null: false
    t.string "new_document_type", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["doc_assessment_id"], name: "index_doc_assessment_reviews_on_doc_assessment_id", unique: true
    t.index ["user_id"], name: "index_doc_assessment_reviews_on_user_id"
  end

  create_table "doc_assessments", force: :cascade do |t|
    t.boolean "confirmed"
    t.datetime "created_at", null: false
    t.bigint "document_id", null: false
    t.text "error"
    t.bigint "input_blob_id", null: false
    t.string "model_id"
    t.string "prompt_version", default: "v1", null: false
    t.jsonb "raw_response_json", default: {}, null: false
    t.jsonb "result_json", default: {}, null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["document_id"], name: "index_doc_assessments_on_document_id"
  end

  create_table "documents", force: :cascade do |t|
    t.boolean "archived", default: false, null: false
    t.float "blur_score"
    t.bigint "client_id"
    t.bigint "contact_record_id"
    t.string "contact_record_type"
    t.datetime "created_at", precision: nil, null: false
    t.string "display_name"
    t.string "document_type", null: false
    t.bigint "documents_request_id"
    t.bigint "intake_id"
    t.integer "person", default: 0, null: false
    t.bigint "tax_return_id"
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "uploaded_by_id"
    t.string "uploaded_by_type"
    t.index ["client_id"], name: "index_documents_on_client_id"
    t.index ["contact_record_type", "contact_record_id"], name: "index_documents_on_contact_record_type_and_contact_record_id"
    t.index ["documents_request_id"], name: "index_documents_on_documents_request_id"
    t.index ["intake_id"], name: "index_documents_on_intake_id"
    t.index ["tax_return_id"], name: "index_documents_on_tax_return_id"
    t.index ["uploaded_by_type", "uploaded_by_id"], name: "index_documents_on_uploaded_by_type_and_uploaded_by_id"
  end

  create_table "documents_requests", force: :cascade do |t|
    t.bigint "client_id"
    t.datetime "completed_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_documents_requests_on_client_id"
  end

  create_table "drivers_licenses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "expiration_date", null: false
    t.date "issue_date", null: false
    t.string "license_number", null: false
    t.string "state", null: false
    t.datetime "updated_at", null: false
  end

  create_table "ds_click_histories", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "w2_logout_add_later", precision: nil
    t.index ["client_id"], name: "index_ds_click_histories_on_client_id", unique: true
  end

  create_table "efile_errors", force: :cascade do |t|
    t.boolean "auto_cancel", default: false
    t.boolean "auto_wait", default: false
    t.string "category"
    t.string "code"
    t.string "correction_path"
    t.datetime "created_at", null: false
    t.boolean "expose", default: false
    t.text "message"
    t.integer "service_type", default: 0, null: false
    t.string "severity"
    t.string "source"
    t.datetime "updated_at", null: false
  end

  create_table "efile_security_informations", force: :cascade do |t|
    t.string "browser_language"
    t.bigint "client_id"
    t.string "client_system_time"
    t.datetime "created_at", null: false
    t.string "device_id"
    t.bigint "efile_submission_id"
    t.inet "ip_address"
    t.string "platform"
    t.decimal "recaptcha_score"
    t.string "timezone"
    t.string "timezone_offset"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.index ["client_id"], name: "index_efile_security_informations_on_client_id"
    t.index ["efile_submission_id"], name: "index_client_efile_security_informations_efile_submissions_id"
  end

  create_table "efile_submission_dependents", force: :cascade do |t|
    t.integer "age_during_tax_year"
    t.datetime "created_at", null: false
    t.bigint "dependent_id"
    t.bigint "efile_submission_id"
    t.boolean "qualifying_child"
    t.boolean "qualifying_ctc"
    t.boolean "qualifying_eitc"
    t.boolean "qualifying_relative"
    t.datetime "updated_at", null: false
    t.index ["dependent_id"], name: "index_efile_submission_dependents_on_dependent_id"
    t.index ["efile_submission_id"], name: "index_efile_submission_dependents_on_efile_submission_id"
  end

  create_table "efile_submission_transition_errors", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "dependent_id"
    t.bigint "efile_error_id"
    t.bigint "efile_submission_id"
    t.bigint "efile_submission_transition_id"
    t.datetime "updated_at", null: false
    t.index ["dependent_id"], name: "index_efile_submission_transition_errors_on_dependent_id"
    t.index ["efile_error_id"], name: "index_efile_submission_transition_errors_on_efile_error_id"
    t.index ["efile_submission_id"], name: "index_efile_submission_transition_errors_on_efile_submission_id"
    t.index ["efile_submission_transition_id"], name: "index_este_on_esti"
  end

  create_table "efile_submission_transitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "efile_submission_id", null: false
    t.jsonb "metadata", default: {}
    t.boolean "most_recent", null: false
    t.integer "sort_key", null: false
    t.string "to_state", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_efile_submission_transitions_on_created_at"
    t.index ["efile_submission_id", "most_recent"], name: "index_efile_submission_transitions_parent_most_recent", unique: true, where: "most_recent"
    t.index ["efile_submission_id", "sort_key"], name: "index_efile_submission_transitions_parent_sort", unique: true
  end

  create_table "efile_submissions", force: :cascade do |t|
    t.boolean "claimed_eitc"
    t.datetime "created_at", null: false
    t.bigint "data_source_id"
    t.string "data_source_type"
    t.string "irs_submission_id"
    t.datetime "last_checked_for_ack_at", precision: nil
    t.jsonb "message_tracker", default: {}
    t.bigint "tax_return_id"
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_efile_submissions_on_created_at"
    t.index ["data_source_type", "data_source_id"], name: "index_efile_submissions_on_data_source"
    t.index ["irs_submission_id"], name: "index_efile_submissions_on_irs_submission_id"
    t.index ["tax_return_id", "id"], name: "index_efile_submissions_on_tax_return_id_and_id", order: { id: :desc }
    t.index ["tax_return_id"], name: "index_efile_submissions_on_tax_return_id"
  end

  create_table "email_access_tokens", force: :cascade do |t|
    t.bigint "client_id"
    t.datetime "created_at", null: false
    t.citext "email_address", null: false
    t.string "token", null: false
    t.string "token_type", default: "link"
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_email_access_tokens_on_client_id"
    t.index ["email_address"], name: "index_email_access_tokens_on_email_address"
    t.index ["token"], name: "index_email_access_tokens_on_token"
  end

  create_table "email_login_requests", force: :cascade do |t|
    t.bigint "email_access_token_id", null: false
    t.string "mailgun_id"
    t.string "mailgun_status"
    t.string "visitor_id", null: false
    t.index ["email_access_token_id"], name: "index_email_login_requests_on_email_access_token_id"
    t.index ["mailgun_id"], name: "index_email_login_requests_on_mailgun_id"
    t.index ["visitor_id"], name: "index_email_login_requests_on_visitor_id"
  end

  create_table "experiment_participants", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "experiment_id"
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.string "treatment"
    t.datetime "updated_at", null: false
    t.index ["experiment_id"], name: "index_experiment_participants_on_experiment_id"
    t.index ["record_type", "record_id"], name: "index_experiment_participants_on_record"
  end

  create_table "experiment_vita_partners", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "experiment_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["experiment_id"], name: "index_experiment_vita_partners_on_experiment_id"
    t.index ["vita_partner_id"], name: "index_experiment_vita_partners_on_vita_partner_id"
  end

  create_table "experiments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled", default: false
    t.string "key"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_experiments_on_key", unique: true
  end

  create_table "faq_categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description_en"
    t.text "description_es"
    t.string "name_en"
    t.string "name_es"
    t.integer "position"
    t.integer "product_type", default: 0, null: false
    t.string "slug"
    t.datetime "updated_at", null: false
  end

  create_table "faq_items", force: :cascade do |t|
    t.text "answer_en"
    t.text "answer_es"
    t.datetime "created_at", null: false
    t.bigint "faq_category_id", null: false
    t.integer "position"
    t.text "question_en"
    t.text "question_es"
    t.tsvector "searchable_data_en"
    t.tsvector "searchable_data_es"
    t.string "slug"
    t.datetime "updated_at", null: false
    t.index ["faq_category_id"], name: "index_faq_items_on_faq_category_id"
    t.index ["searchable_data_en"], name: "index_faq_items_on_searchable_data_en", using: :gin
    t.index ["searchable_data_es"], name: "index_faq_items_on_searchable_data_es", using: :gin
  end

  create_table "faq_question_group_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "faq_item_id", null: false
    t.string "group_name"
    t.integer "position"
    t.datetime "updated_at", null: false
    t.index ["faq_item_id"], name: "index_faq_question_group_items_on_faq_item_id"
  end

  create_table "faq_surveys", force: :cascade do |t|
    t.integer "answer", default: 0, null: false
    t.datetime "created_at", null: false
    t.string "question_key", null: false
    t.datetime "updated_at", null: false
    t.string "visitor_id", null: false
    t.index ["visitor_id", "question_key"], name: "index_faq_surveys_on_visitor_id_and_question_key"
  end

  create_table "flipper_features", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "feature_key", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.string "value"
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true
  end

  create_table "fraud_indicators", force: :cascade do |t|
    t.datetime "activated_at", precision: nil
    t.datetime "created_at", null: false
    t.text "description"
    t.string "indicator_attributes", default: [], array: true
    t.string "indicator_type"
    t.string "list_model_name"
    t.float "multiplier"
    t.string "name"
    t.integer "points"
    t.string "query_model_name"
    t.string "reference"
    t.float "threshold"
    t.datetime "updated_at", null: false
  end

  create_table "fraud_indicators_domains", force: :cascade do |t|
    t.datetime "activated_at", precision: nil
    t.datetime "created_at", null: false
    t.string "name"
    t.boolean "risky"
    t.boolean "safe"
    t.datetime "updated_at", null: false
    t.index ["risky"], name: "index_fraud_indicators_domains_on_risky"
    t.index ["safe"], name: "index_fraud_indicators_domains_on_safe"
  end

  create_table "fraud_indicators_routing_numbers", force: :cascade do |t|
    t.datetime "activated_at", precision: nil
    t.string "bank_name"
    t.datetime "created_at", null: false
    t.integer "extra_points"
    t.string "routing_number"
    t.datetime "updated_at", null: false
  end

  create_table "fraud_indicators_timezones", force: :cascade do |t|
    t.datetime "activated_at", precision: nil
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "fraud_scores", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "efile_submission_id"
    t.integer "score"
    t.jsonb "snapshot"
    t.datetime "updated_at", null: false
    t.index ["efile_submission_id"], name: "index_fraud_scores_on_efile_submission_id"
  end

  create_table "greeter_coalition_join_records", force: :cascade do |t|
    t.bigint "coalition_id", null: false
    t.datetime "created_at", null: false
    t.bigint "greeter_role_id", null: false
    t.datetime "updated_at", null: false
    t.index ["coalition_id"], name: "index_greeter_coalition_join_records_on_coalition_id"
    t.index ["greeter_role_id"], name: "index_greeter_coalition_join_records_on_greeter_role_id"
  end

  create_table "greeter_organization_join_records", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "greeter_role_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["greeter_role_id"], name: "index_greeter_organization_join_records_on_greeter_role_id"
    t.index ["vita_partner_id"], name: "index_greeter_organization_join_records_on_vita_partner_id"
  end

  create_table "greeter_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "incoming_emails", force: :cascade do |t|
    t.integer "attachment_count"
    t.string "body_html"
    t.string "body_plain"
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.citext "from", null: false
    t.string "message_id"
    t.string "received"
    t.datetime "received_at", precision: nil, null: false
    t.string "recipient", null: false
    t.string "sender", null: false
    t.string "stripped_html"
    t.string "stripped_signature"
    t.string "stripped_text"
    t.string "subject"
    t.citext "to"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.index ["client_id"], name: "index_incoming_emails_on_client_id"
    t.index ["created_at"], name: "index_incoming_emails_on_created_at"
  end

  create_table "incoming_portal_messages", force: :cascade do |t|
    t.text "body"
    t.bigint "client_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_incoming_portal_messages_on_client_id"
    t.index ["created_at"], name: "index_incoming_portal_messages_on_created_at"
  end

  create_table "incoming_text_messages", force: :cascade do |t|
    t.string "body"
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.string "from_phone_number", null: false
    t.datetime "received_at", precision: nil, null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_incoming_text_messages_on_client_id"
    t.index ["created_at"], name: "index_incoming_text_messages_on_created_at"
  end

  create_table "intake_archives", force: :cascade do |t|
    t.integer "had_student_in_family"
    t.integer "needs_help_2017"
    t.integer "spouse_was_on_visa"
    t.integer "was_on_visa"
  end

  create_table "intakes", force: :cascade do |t|
    t.string "additional_info"
    t.text "additional_notes_comments"
    t.integer "adopted_child", default: 0, null: false
    t.integer "advance_ctc_amount_received"
    t.integer "advance_ctc_entry_method", default: 0, null: false
    t.integer "already_applied_for_stimulus", default: 0, null: false
    t.integer "already_filed", default: 0, null: false
    t.integer "balance_pay_from_bank", default: 0, null: false
    t.text "bank_account_number"
    t.integer "bank_account_type", default: 0, null: false
    t.string "bank_name"
    t.string "bank_routing_number"
    t.integer "bought_employer_health_insurance", default: 0, null: false
    t.integer "bought_energy_efficient_items"
    t.integer "bought_marketplace_health_insurance", default: 0, null: false
    t.integer "brought_last_years_return", default: 0, null: false
    t.integer "cannot_claim_me_as_a_dependent", default: 0, null: false
    t.string "canonical_email_address"
    t.string "city"
    t.integer "claim_eitc", default: 0, null: false
    t.integer "claim_owed_stimulus_money", default: 0, null: false
    t.integer "claimed_by_another", default: 0, null: false
    t.bigint "client_id"
    t.datetime "completed_at", precision: nil
    t.datetime "completed_yes_no_questions_at", precision: nil
    t.integer "consented_to_legal", default: 0, null: false
    t.boolean "continued_at_capacity", default: false
    t.integer "contributed_to_401k", default: 0, null: false
    t.integer "contributed_to_ira", default: 0, null: false
    t.integer "contributed_to_other_retirement_account", default: 0, null: false
    t.integer "contributed_to_roth_ira", default: 0, null: false
    t.datetime "created_at", null: false
    t.string "current_step"
    t.integer "cv_1095a_cb", default: 0, null: false
    t.integer "cv_1098_cb", default: 0, null: false
    t.integer "cv_1098_count"
    t.integer "cv_1098e_cb", default: 0, null: false
    t.integer "cv_1098t_cb", default: 0, null: false
    t.integer "cv_1099a_cb", default: 0, null: false
    t.integer "cv_1099b_cb", default: 0, null: false
    t.integer "cv_1099b_count"
    t.integer "cv_1099c_cb", default: 0, null: false
    t.integer "cv_1099div_cb", default: 0, null: false
    t.integer "cv_1099div_count"
    t.integer "cv_1099g_cb", default: 0, null: false
    t.integer "cv_1099g_count"
    t.integer "cv_1099int_cb", default: 0, null: false
    t.integer "cv_1099int_count"
    t.integer "cv_1099k_cb", default: 0, null: false
    t.integer "cv_1099k_count"
    t.integer "cv_1099misc_cb", default: 0, null: false
    t.integer "cv_1099misc_count"
    t.integer "cv_1099nec_cb", default: 0, null: false
    t.integer "cv_1099nec_count"
    t.integer "cv_1099r_cb", default: 0, null: false
    t.decimal "cv_1099r_charitable_dist_amt", precision: 12, scale: 2
    t.integer "cv_1099r_charitable_dist_cb", default: 0, null: false
    t.integer "cv_1099r_count"
    t.integer "cv_1099s_cb", default: 0, null: false
    t.string "cv_14c_page_3_notes_part_1"
    t.string "cv_14c_page_3_notes_part_2"
    t.string "cv_14c_page_3_notes_part_3"
    t.integer "cv_alimony_excluded_from_income_cb", default: 0, null: false
    t.integer "cv_alimony_income_adjustment_yn_cb", default: 0, null: false
    t.decimal "cv_alimony_income_amt", precision: 12, scale: 2
    t.integer "cv_alimony_income_cb", default: 0, null: false
    t.integer "cv_capital_loss_carryover_cb", default: 0, null: false
    t.integer "cv_child_dependent_care_credit_cb", default: 0, null: false
    t.integer "cv_disability_benefits_1099r_or_w2_cb", default: 0, null: false
    t.integer "cv_disability_benefits_1099r_or_w2_count"
    t.integer "cv_disaster_relief_impacts_return_cb", default: 0, null: false
    t.integer "cv_edu_credit_or_tuition_deduction_cb", default: 0, null: false
    t.decimal "cv_edu_expenses_deduction_amt", precision: 12, scale: 2
    t.integer "cv_edu_expenses_deduction_cb", default: 0, null: false
    t.integer "cv_eitc_ctc_aotc_hoh_disallowed_in_a_prev_yr_cb", default: 0, null: false
    t.integer "cv_eligible_for_litc_referral_cb", default: 0, null: false
    t.integer "cv_energy_efficient_home_improv_credit_cb", default: 0, null: false
    t.decimal "cv_estimated_tax_payments_amt", precision: 12, scale: 2
    t.integer "cv_estimated_tax_payments_cb", default: 0, null: false
    t.integer "cv_had_tips_cb", default: 0, null: false
    t.integer "cv_hsa_contrib_cb", default: 0, null: false
    t.integer "cv_hsa_distrib_cb", default: 0, null: false
    t.integer "cv_itemized_last_year_cb", default: 0, null: false
    t.decimal "cv_last_years_refund_applied_to_this_yr_amt", precision: 12, scale: 2
    t.integer "cv_last_years_refund_applied_to_this_yr_cb", default: 0, null: false
    t.integer "cv_last_years_return_available_cb", default: 0, null: false
    t.decimal "cv_local_tax_refund_amt", precision: 12, scale: 2
    t.integer "cv_local_tax_refund_cb", default: 0, null: false
    t.integer "cv_med_expense_itemized_deduction_cb", default: 0, null: false
    t.integer "cv_med_expense_standard_deduction_cb", default: 0, null: false
    t.integer "cv_other_income_cb", default: 0, null: false
    t.integer "cv_other_income_reported_elsewhere_cb", default: 0, null: false
    t.string "cv_p2_notes_comments"
    t.decimal "cv_paid_alimony_w_spouse_ssn_amt", precision: 12, scale: 2
    t.integer "cv_paid_alimony_w_spouse_ssn_cb", default: 0, null: false
    t.decimal "cv_rental_expense_amt", precision: 12, scale: 2
    t.integer "cv_rental_expense_cb", default: 0, null: false
    t.integer "cv_rental_income_cb", default: 0, null: false
    t.integer "cv_schedule_c_cb", default: 0, null: false
    t.decimal "cv_schedule_c_expenses_amt", precision: 12, scale: 2
    t.integer "cv_schedule_c_expenses_cb", default: 0, null: false
    t.integer "cv_ssa1099_rrb1099_cb", default: 0, null: false
    t.integer "cv_ssa1099_rrb1099_count"
    t.string "cv_tax_credit_disallowed_reason"
    t.integer "cv_taxable_scholarship_income_cb", default: 0, null: false
    t.integer "cv_w2g_or_other_gambling_winnings_cb", default: 0, null: false
    t.integer "cv_w2g_or_other_gambling_winnings_count"
    t.integer "cv_w2s_cb", default: 0, null: false
    t.integer "cv_w2s_count"
    t.integer "demographic_disability", default: 0, null: false
    t.integer "demographic_english_conversation", default: 0, null: false
    t.integer "demographic_english_reading", default: 0, null: false
    t.boolean "demographic_primary_american_indian_alaska_native"
    t.boolean "demographic_primary_asian"
    t.boolean "demographic_primary_black_african_american"
    t.integer "demographic_primary_ethnicity", default: 0, null: false
    t.boolean "demographic_primary_hispanic_latino"
    t.boolean "demographic_primary_mena"
    t.boolean "demographic_primary_native_hawaiian_pacific_islander"
    t.boolean "demographic_primary_prefer_not_to_answer_race"
    t.boolean "demographic_primary_white"
    t.boolean "demographic_questions_hub_edit", default: false
    t.integer "demographic_questions_opt_in", default: 0, null: false
    t.boolean "demographic_spouse_american_indian_alaska_native"
    t.boolean "demographic_spouse_asian"
    t.boolean "demographic_spouse_black_african_american"
    t.integer "demographic_spouse_ethnicity", default: 0, null: false
    t.boolean "demographic_spouse_hispanic_latino"
    t.boolean "demographic_spouse_mena"
    t.boolean "demographic_spouse_native_hawaiian_pacific_islander"
    t.boolean "demographic_spouse_prefer_not_to_answer_race"
    t.boolean "demographic_spouse_white"
    t.integer "demographic_veteran", default: 0, null: false
    t.boolean "disallowed_ctc"
    t.integer "divorced", default: 0, null: false
    t.string "divorced_year"
    t.integer "eip1_amount_received"
    t.integer "eip1_and_2_amount_received_confidence"
    t.integer "eip1_entry_method", default: 0, null: false
    t.integer "eip2_amount_received"
    t.integer "eip2_entry_method", default: 0, null: false
    t.integer "eip3_amount_received"
    t.integer "eip3_entry_method", default: 0, null: false
    t.boolean "eip_only"
    t.citext "email_address"
    t.datetime "email_address_verified_at", precision: nil
    t.string "email_domain"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.datetime "email_unsubscribed_at"
    t.integer "ever_married", default: 0, null: false
    t.integer "ever_owned_home", default: 0, null: false
    t.integer "exceeded_investment_income_limit", default: 0
    t.string "feedback"
    t.integer "feeling_about_taxes", default: 0, null: false
    t.integer "filed_2020", default: 0, null: false
    t.integer "filed_prior_tax_year", default: 0, null: false
    t.integer "filing_for_stimulus", default: 0, null: false
    t.integer "filing_joint", default: 0, null: false
    t.string "final_info"
    t.integer "former_foster_youth", default: 0, null: false
    t.integer "full_time_student_less_than_five_months", default: 0, null: false
    t.integer "got_married_during_tax_year", default: 0, null: false
    t.integer "had_asset_sale_income", default: 0, null: false
    t.integer "had_capital_loss_carryover", default: 0, null: false
    t.integer "had_cash_check_digital_assets", default: 0, null: false
    t.integer "had_debt_forgiven", default: 0, null: false
    t.integer "had_dependents", default: 0, null: false
    t.integer "had_disability", default: 0, null: false
    t.integer "had_disability_income", default: 0, null: false
    t.integer "had_disaster_loss", default: 0, null: false
    t.string "had_disaster_loss_where"
    t.integer "had_disqualifying_non_w2_income"
    t.integer "had_farm_income", default: 0, null: false
    t.integer "had_gambling_income", default: 0, null: false
    t.integer "had_hsa", default: 0, null: false
    t.integer "had_interest_income", default: 0, null: false
    t.integer "had_local_tax_refund", default: 0, null: false
    t.integer "had_medicaid_medicare", default: 0, null: false
    t.integer "had_other_income", default: 0, null: false
    t.integer "had_qualifying_child_under_17", default: 0, null: false
    t.integer "had_qualifying_child_under_6", default: 0, null: false
    t.integer "had_rental_income", default: 0, null: false
    t.integer "had_rental_income_and_used_dwelling_as_residence", default: 0, null: false
    t.integer "had_rental_income_from_personal_property", default: 0, null: false
    t.integer "had_retirement_income", default: 0, null: false
    t.integer "had_scholarships", default: 0, null: false
    t.integer "had_self_employment_income", default: 0, null: false
    t.integer "had_social_security_income", default: 0, null: false
    t.integer "had_social_security_or_retirement", default: 0, null: false
    t.integer "had_student_in_family", default: 0, null: false
    t.integer "had_tax_credit_disallowed", default: 0, null: false
    t.integer "had_tips", default: 0, null: false
    t.integer "had_unemployment_income", default: 0, null: false
    t.integer "had_w2s", default: 0, null: false
    t.integer "had_wages", default: 0, null: false
    t.boolean "has_crypto_income", default: false
    t.integer "has_primary_ip_pin", default: 0, null: false
    t.integer "has_spouse_ip_pin", default: 0, null: false
    t.integer "has_ssn_of_alimony_recipient", default: 0, null: false
    t.string "hashed_primary_ssn"
    t.string "hashed_spouse_ssn"
    t.integer "have_income_tax_documents", default: 0
    t.integer "home_location"
    t.integer "homeless_youth", default: 0, null: false
    t.integer "income_over_limit", default: 0, null: false
    t.string "interview_timing_preference"
    t.integer "irs_language_preference"
    t.integer "issued_identity_pin", default: 0, null: false
    t.integer "job_count"
    t.integer "lived_with_spouse", default: 0, null: false
    t.integer "lived_without_spouse", default: 0, null: false
    t.string "locale"
    t.integer "made_estimated_tax_payments", default: 0, null: false
    t.decimal "made_estimated_tax_payments_amount", precision: 12, scale: 2
    t.integer "married", default: 0, null: false
    t.integer "married_for_all_of_tax_year", default: 0, null: false
    t.integer "married_last_day_of_year", default: 0, null: false
    t.bigint "matching_previous_year_intake_id"
    t.integer "multiple_states", default: 0, null: false
    t.boolean "navigator_has_verified_client_identity"
    t.string "navigator_name"
    t.integer "need_itin_help", default: 0, null: false
    t.integer "needs_help_current_year", default: 0, null: false
    t.integer "needs_help_previous_year_1", default: 0, null: false
    t.integer "needs_help_previous_year_2", default: 0, null: false
    t.integer "needs_help_previous_year_3", default: 0, null: false
    t.datetime "needs_to_flush_searchable_data_set_at", precision: nil
    t.integer "new_vehicle_purchased", default: 0
    t.integer "no_eligibility_checks_apply", default: 0, null: false
    t.integer "no_ssn", default: 0, null: false
    t.integer "not_full_time_student", default: 0, null: false
    t.string "other_income_types"
    t.integer "paid_alimony", default: 0, null: false
    t.integer "paid_charitable_contributions", default: 0, null: false
    t.integer "paid_dependent_care", default: 0, null: false
    t.integer "paid_local_tax", default: 0, null: false
    t.integer "paid_medical_expenses", default: 0, null: false
    t.integer "paid_mortgage_interest", default: 0, null: false
    t.integer "paid_post_secondary_educational_expenses", default: 0, null: false
    t.integer "paid_retirement_contributions", default: 0, null: false
    t.integer "paid_school_supplies", default: 0, null: false
    t.integer "paid_self_employment_expenses", default: 0, null: false
    t.integer "paid_student_loan_interest", default: 0, null: false
    t.integer "payment_in_installments", default: 0, null: false
    t.string "phone_carrier"
    t.string "phone_number"
    t.integer "phone_number_can_receive_texts", default: 0, null: false
    t.string "phone_number_type"
    t.string "preferred_interview_language"
    t.string "preferred_name"
    t.string "preferred_written_language"
    t.integer "presidential_campaign_fund_donation", default: 0, null: false
    t.integer "primary_active_armed_forces", default: 0, null: false
    t.date "primary_birth_date"
    t.integer "primary_consented_to_service", default: 0, null: false
    t.inet "primary_consented_to_service_ip"
    t.bigint "primary_drivers_license_id"
    t.string "primary_first_name"
    t.text "primary_ip_pin"
    t.string "primary_job_title"
    t.text "primary_last_four_ssn"
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.integer "primary_owned_or_held_any_digital_currencies", default: 0, null: false
    t.integer "primary_prior_year_agi_amount"
    t.string "primary_prior_year_signature_pin"
    t.text "primary_signature_pin"
    t.datetime "primary_signature_pin_at", precision: nil
    t.text "primary_ssn"
    t.string "primary_suffix"
    t.integer "primary_tin_type"
    t.integer "primary_us_citizen", default: 0, null: false
    t.integer "primary_visa", default: 0, null: false
    t.integer "product_year", null: false
    t.integer "receive_written_communication", default: 0, null: false
    t.integer "received_advance_ctc_payment"
    t.integer "received_alimony", default: 0, null: false
    t.integer "received_homebuyer_credit", default: 0, null: false
    t.integer "received_irs_letter", default: 0, null: false
    t.integer "received_stimulus_payment", default: 0, null: false
    t.string "referrer"
    t.integer "refund_check_by_mail"
    t.integer "refund_direct_deposit"
    t.string "refund_other"
    t.integer "refund_other_cb", default: 0, null: false
    t.integer "refund_payment_method", default: 0, null: false
    t.integer "register_to_vote", default: 0, null: false
    t.integer "reported_asset_sale_loss", default: 0, null: false
    t.integer "reported_self_employment_loss", default: 0, null: false
    t.string "requested_docs_token"
    t.datetime "requested_docs_token_created_at", precision: nil
    t.datetime "routed_at", precision: nil
    t.string "routing_criteria"
    t.string "routing_value"
    t.integer "satisfaction_face", default: 0, null: false
    t.integer "savings_purchase_bond", default: 0, null: false
    t.integer "savings_split_refund", default: 0, null: false
    t.tsvector "searchable_data"
    t.integer "separated", default: 0, null: false
    t.string "separated_year"
    t.integer "service_preference", default: 0
    t.integer "signature_method", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "sms_phone_number"
    t.datetime "sms_phone_number_verified_at", precision: nil
    t.datetime "sms_unsubscribed_at"
    t.integer "sold_a_home", default: 0, null: false
    t.integer "sold_assets", default: 0, null: false
    t.string "source"
    t.integer "spouse_active_armed_forces", default: 0
    t.string "spouse_auth_token"
    t.date "spouse_birth_date"
    t.integer "spouse_consented_to_service", default: 0, null: false
    t.datetime "spouse_consented_to_service_at", precision: nil
    t.inet "spouse_consented_to_service_ip"
    t.bigint "spouse_drivers_license_id"
    t.citext "spouse_email_address"
    t.integer "spouse_filed_prior_tax_year", default: 0, null: false
    t.string "spouse_first_name"
    t.integer "spouse_had_disability", default: 0, null: false
    t.text "spouse_ip_pin"
    t.integer "spouse_issued_identity_pin", default: 0, null: false
    t.string "spouse_job_title"
    t.text "spouse_last_four_ssn"
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.integer "spouse_owned_or_held_any_digital_currencies", default: 0, null: false
    t.string "spouse_phone_number"
    t.integer "spouse_prior_year_agi_amount"
    t.string "spouse_prior_year_signature_pin"
    t.text "spouse_signature_pin"
    t.datetime "spouse_signature_pin_at", precision: nil
    t.text "spouse_ssn"
    t.string "spouse_suffix"
    t.integer "spouse_tin_type"
    t.integer "spouse_us_citizen", default: 0, null: false
    t.integer "spouse_visa", default: 0, null: false
    t.integer "spouse_was_blind", default: 0, null: false
    t.integer "spouse_was_full_time_student", default: 0, null: false
    t.string "state"
    t.string "state_of_residence"
    t.string "street_address"
    t.string "street_address2"
    t.integer "tax_credit_disallowed_year"
    t.string "timezone"
    t.integer "triage_filing_frequency", default: 0, null: false
    t.integer "triage_filing_status", default: 0, null: false
    t.integer "triage_income_level", default: 0, null: false
    t.integer "triage_vita_income_ineligible", default: 0, null: false
    t.string "type"
    t.datetime "updated_at", null: false
    t.string "urbanization"
    t.boolean "use_primary_name_for_name_control", default: false
    t.boolean "used_itin_certifying_acceptance_agent", default: false, null: false
    t.integer "usps_address_late_verification_attempts", default: 0
    t.datetime "usps_address_verified_at"
    t.boolean "viewed_at_capacity", default: false
    t.string "vin_number"
    t.string "visitor_id"
    t.bigint "vita_partner_id"
    t.integer "wants_to_itemize", default: 0, null: false
    t.integer "was_blind", default: 0, null: false
    t.integer "was_full_time_student", default: 0, null: false
    t.integer "widowed", default: 0, null: false
    t.string "widowed_year"
    t.boolean "with_drivers_license_photo_id", default: false
    t.boolean "with_general_navigator", default: false
    t.boolean "with_incarcerated_navigator", default: false
    t.boolean "with_itin_taxpayer_id", default: false
    t.boolean "with_limited_english_navigator", default: false
    t.boolean "with_other_state_photo_id", default: false
    t.boolean "with_passport_photo_id", default: false
    t.boolean "with_social_security_taxpayer_id", default: false
    t.boolean "with_unhoused_navigator", default: false
    t.boolean "with_vita_approved_photo_id", default: false
    t.boolean "with_vita_approved_taxpayer_id", default: false
    t.string "zip_code"
    t.string "hashed_email"
    t.integer "cv_qualified_overtime_cb", default: 0, null: false
    t.integer "cv_qualified_overtime_count"
    t.index ["canonical_email_address"], name: "index_intakes_on_canonical_email_address"
    t.index ["client_id"], name: "index_intakes_on_client_id"
    t.index ["completed_at"], name: "index_intakes_on_completed_at", where: "(completed_at IS NOT NULL)"
    t.index ["email_address"], name: "index_intakes_on_email_address"
    t.index ["email_domain"], name: "index_intakes_on_email_domain"
    t.index ["hashed_email"], name: "index_intakes_on_hashed_email"
    t.index ["hashed_primary_ssn"], name: "index_intakes_on_hashed_primary_ssn"
    t.index ["locale"], name: "index_intakes_on_locale"
    t.index ["matching_previous_year_intake_id"], name: "index_intakes_on_matching_previous_year_intake_id"
    t.index ["needs_to_flush_searchable_data_set_at"], name: "index_intakes_on_needs_to_flush_searchable_data_set_at", where: "(needs_to_flush_searchable_data_set_at IS NOT NULL)"
    t.index ["phone_number"], name: "index_intakes_on_phone_number"
    t.index ["preferred_interview_language"], name: "index_intakes_on_preferred_interview_language"
    t.index ["primary_consented_to_service"], name: "index_intakes_on_primary_consented_to_service"
    t.index ["primary_drivers_license_id"], name: "index_intakes_on_primary_drivers_license_id"
    t.index ["searchable_data"], name: "index_intakes_on_searchable_data", using: :gin
    t.index ["sms_phone_number"], name: "index_intakes_on_sms_phone_number"
    t.index ["spouse_drivers_license_id"], name: "index_intakes_on_spouse_drivers_license_id"
    t.index ["spouse_email_address"], name: "index_intakes_on_spouse_email_address"
    t.index ["state_of_residence"], name: "index_intakes_on_state_of_residence"
    t.index ["type"], name: "index_intakes_on_type"
    t.index ["vita_partner_id"], name: "index_intakes_on_vita_partner_id"
    t.index ["with_general_navigator"], name: "index_intakes_on_with_general_navigator", where: "(with_general_navigator = true)"
    t.index ["with_incarcerated_navigator"], name: "index_intakes_on_with_incarcerated_navigator", where: "(with_incarcerated_navigator = true)"
    t.index ["with_limited_english_navigator"], name: "index_intakes_on_with_limited_english_navigator", where: "(with_limited_english_navigator = true)"
    t.index ["with_unhoused_navigator"], name: "index_intakes_on_with_unhoused_navigator", where: "(with_unhoused_navigator = true)"
  end

  create_table "internal_emails", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "mail_args", default: {}
    t.string "mail_class"
    t.string "mail_method"
    t.datetime "updated_at", null: false
    t.index ["mail_class", "mail_method", "mail_args"], name: "idx_internal_emails_mail_info"
  end

  create_table "notes", force: :cascade do |t|
    t.text "body"
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["client_id"], name: "index_notes_on_client_id"
    t.index ["user_id"], name: "index_notes_on_user_id"
  end

  create_table "organization_lead_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["vita_partner_id"], name: "index_organization_lead_roles_on_vita_partner_id"
  end

  create_table "outbound_calls", force: :cascade do |t|
    t.bigint "client_id"
    t.datetime "created_at", null: false
    t.string "from_phone_number", null: false
    t.text "note"
    t.integer "queue_time_ms"
    t.string "to_phone_number", null: false
    t.integer "twilio_call_duration"
    t.string "twilio_sid"
    t.string "twilio_status"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["client_id"], name: "index_outbound_calls_on_client_id"
    t.index ["created_at"], name: "index_outbound_calls_on_created_at"
    t.index ["user_id"], name: "index_outbound_calls_on_user_id"
  end

  create_table "outgoing_emails", force: :cascade do |t|
    t.string "body", null: false
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.string "mailgun_status", default: "sending"
    t.string "message_id"
    t.datetime "sent_at", precision: nil
    t.string "subject", null: false
    t.citext "to", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["client_id"], name: "index_outgoing_emails_on_client_id"
    t.index ["created_at"], name: "index_outgoing_emails_on_created_at"
    t.index ["message_id"], name: "index_outgoing_emails_on_message_id"
    t.index ["user_id"], name: "index_outgoing_emails_on_user_id"
  end

  create_table "outgoing_message_statuses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "delivery_status"
    t.string "error_code"
    t.text "message_id"
    t.integer "message_type", null: false
    t.bigint "parent_id", null: false
    t.string "parent_type", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_type", "parent_id"], name: "index_outgoing_message_statuses_on_parent"
  end

  create_table "outgoing_text_messages", force: :cascade do |t|
    t.string "body", null: false
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.string "error_code"
    t.datetime "sent_at", precision: nil
    t.string "to_phone_number", null: false
    t.string "twilio_sid"
    t.string "twilio_status"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["client_id"], name: "index_outgoing_text_messages_on_client_id"
    t.index ["created_at"], name: "index_outgoing_text_messages_on_created_at"
    t.index ["user_id"], name: "index_outgoing_text_messages_on_user_id"
  end

  create_table "paused_email_domains", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.citext "domain", null: false
    t.datetime "paused_until"
    t.string "reason"
    t.datetime "updated_at", null: false
    t.index ["domain"], name: "index_paused_email_domains_on_domain", unique: true
    t.index ["paused_until"], name: "index_paused_email_domains_on_paused_until"
  end

  create_table "provider_scrapes", force: :cascade do |t|
    t.integer "archived_count", default: 0, null: false
    t.integer "changed_count", default: 0, null: false
    t.datetime "created_at", precision: nil, null: false
    t.integer "created_count", default: 0, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "recaptcha_scores", force: :cascade do |t|
    t.string "action", null: false
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.decimal "score", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_recaptcha_scores_on_client_id"
  end

  create_table "reports", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "data"
    t.datetime "generated_at", precision: nil
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["generated_at"], name: "index_reports_on_generated_at"
  end

  create_table "signup_selections", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "filename", null: false
    t.integer "id_array", null: false, array: true
    t.integer "signup_type", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["user_id"], name: "index_signup_selections_on_user_id"
  end

  create_table "signups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "ctc_2022_open_message_sent_at", precision: nil
    t.citext "email_address"
    t.string "name"
    t.string "phone_number"
    t.datetime "puerto_rico_open_message_sent_at"
    t.datetime "updated_at", null: false
    t.string "zip_code"
  end

  create_table "site_coordinator_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "site_coordinator_roles_vita_partners", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "site_coordinator_role_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["site_coordinator_role_id"], name: "index_scr_vita_partners_on_scr_id"
    t.index ["vita_partner_id"], name: "index_site_coordinator_roles_vita_partners_on_vita_partner_id"
  end

  create_table "solid_cache_entries", force: :cascade do |t|
    t.integer "byte_size", null: false
    t.datetime "created_at", null: false
    t.binary "key", null: false
    t.bigint "key_hash", null: false
    t.binary "value", null: false
    t.index ["byte_size"], name: "index_solid_cache_entries_on_byte_size"
    t.index ["key_hash", "byte_size"], name: "index_solid_cache_entries_on_key_hash_and_byte_size"
    t.index ["key_hash"], name: "index_solid_cache_entries_on_key_hash", unique: true
  end

  create_table "source_parameters", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["code"], name: "index_source_parameters_on_code", unique: true
    t.index ["vita_partner_id"], name: "index_source_parameters_on_vita_partner_id"
  end

  create_table "state_file1099_gs", force: :cascade do |t|
    t.integer "address_confirmation", default: 0, null: false
    t.datetime "created_at", null: false
    t.decimal "federal_income_tax_withheld_amount", precision: 12, scale: 2
    t.integer "had_box_11", default: 0, null: false
    t.bigint "intake_id", null: false
    t.string "intake_type", null: false
    t.string "payer_city"
    t.string "payer_name"
    t.string "payer_street_address"
    t.string "payer_tin"
    t.string "payer_zip"
    t.integer "recipient", default: 0, null: false
    t.string "recipient_city"
    t.string "recipient_state"
    t.string "recipient_street_address"
    t.string "recipient_street_address_apartment"
    t.string "recipient_zip"
    t.string "state_identification_number"
    t.decimal "state_income_tax_withheld_amount", precision: 12, scale: 2
    t.decimal "unemployment_compensation_amount", precision: 12, scale: 2
    t.datetime "updated_at", null: false
    t.index ["intake_type", "intake_id"], name: "index_state_file1099_gs_on_intake"
  end

  create_table "state_file1099_rs", force: :cascade do |t|
    t.decimal "capital_gain_amount", precision: 12, scale: 2
    t.datetime "created_at", null: false
    t.integer "designated_roth_account_first_year"
    t.string "distribution_code"
    t.decimal "federal_income_tax_withheld_amount", precision: 12, scale: 2
    t.decimal "gross_distribution_amount", precision: 12, scale: 2
    t.bigint "intake_id", null: false
    t.string "intake_type", null: false
    t.string "payer_address_line1"
    t.string "payer_address_line2"
    t.string "payer_city_name"
    t.string "payer_identification_number"
    t.string "payer_name"
    t.string "payer_name2"
    t.string "payer_name_control"
    t.string "payer_state_code"
    t.string "payer_state_identification_number"
    t.string "payer_zip"
    t.string "phone_number"
    t.string "recipient_address_line1"
    t.string "recipient_address_line2"
    t.string "recipient_city_name"
    t.string "recipient_name"
    t.string "recipient_ssn"
    t.string "recipient_state_code"
    t.string "recipient_zip"
    t.boolean "standard"
    t.string "state_code"
    t.decimal "state_distribution_amount", precision: 12, scale: 2
    t.bigint "state_specific_followup_id"
    t.string "state_specific_followup_type"
    t.decimal "state_tax_withheld_amount", precision: 12, scale: 2
    t.decimal "taxable_amount", precision: 12, scale: 2
    t.boolean "taxable_amount_not_determined"
    t.boolean "total_distribution"
    t.datetime "updated_at", null: false
    t.index ["intake_type", "intake_id"], name: "index_state_file1099_rs_on_intake"
    t.index ["state_specific_followup_type", "state_specific_followup_id"], name: "index_state_file1099_rs_on_state_specific_followup"
  end

  create_table "state_file_analytics", force: :cascade do |t|
    t.integer "az_credit_for_contributions_to_public_schools"
    t.integer "az_credit_for_contributions_to_qcos"
    t.integer "az_pension_exclusion_government"
    t.integer "az_pension_exclusion_uniformed_services"
    t.integer "canceled_data_transfer_count", default: 0
    t.datetime "created_at", null: false
    t.integer "dependent_tax_credit"
    t.integer "empire_state_child_credit"
    t.integer "excise_credit"
    t.integer "family_income_tax_credit"
    t.integer "fed_eitc_amount"
    t.integer "fed_refund_amt"
    t.integer "filing_status"
    t.integer "household_fed_agi"
    t.integer "id_retirement_benefits_deduction"
    t.datetime "initiate_data_transfer_first_visit_at"
    t.integer "initiate_df_data_transfer_clicks", default: 0
    t.integer "md_child_dep_care_credit"
    t.integer "md_child_dep_care_subtraction"
    t.integer "md_ctc"
    t.integer "md_eic"
    t.integer "md_income_us_gov_subtraction"
    t.integer "md_local_eic"
    t.integer "md_local_poverty_credit"
    t.integer "md_military_retirement_subtraction"
    t.integer "md_poverty_credit"
    t.integer "md_primary_pension_exclusion"
    t.integer "md_public_safety_subtraction"
    t.integer "md_refundable_child_dep_care_credit"
    t.integer "md_refundable_eic"
    t.integer "md_senior_tax_credit"
    t.integer "md_spouse_pension_exclusion"
    t.integer "md_ssa_benefits_subtraction"
    t.integer "md_stpickup_addition"
    t.integer "md_total_pension_exclusion"
    t.integer "md_two_income_subtraction"
    t.datetime "name_dob_first_visit_at"
    t.integer "nc_retirement_benefits_bailey"
    t.integer "nc_retirement_benefits_uniformed_services"
    t.integer "nyc_eitc"
    t.integer "nyc_household_credit"
    t.integer "nyc_school_tax_credit"
    t.integer "nys_eitc"
    t.integer "nys_household_credit"
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.integer "refund_or_owed_amount"
    t.datetime "updated_at", null: false
    t.string "zip_code"
    t.index ["record_type", "record_id"], name: "index_state_file_analytics_on_record"
  end

  create_table "state_file_archived_intake_access_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "details", default: "{}"
    t.integer "event_type"
    t.bigint "state_file_archived_intake_id"
    t.bigint "state_file_archived_intake_request_id"
    t.datetime "updated_at", null: false
  end

  create_table "state_file_archived_intake_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address"
    t.integer "failed_attempts", default: 0, null: false
    t.string "fake_address_1"
    t.string "fake_address_2"
    t.string "ip_address"
    t.datetime "locked_at"
    t.bigint "state_file_archived_intake_id"
    t.datetime "updated_at", null: false
    t.index ["state_file_archived_intake_id"], name: "idx_on_state_file_archived_intake_id_7dd0f99380"
  end

  create_table "state_file_archived_intakes", force: :cascade do |t|
    t.integer "contact_preference", default: 0, null: false
    t.datetime "created_at", null: false
    t.string "email_address"
    t.integer "failed_attempts", default: 0, null: false
    t.string "fake_address_1"
    t.string "fake_address_2"
    t.string "hashed_ssn"
    t.datetime "locked_at"
    t.string "mailing_apartment"
    t.string "mailing_city"
    t.string "mailing_state"
    t.string "mailing_street"
    t.string "mailing_zip"
    t.datetime "permanently_locked_at"
    t.string "phone_number"
    t.string "state_code"
    t.integer "tax_year"
    t.boolean "unsubscribed_from_email", default: false, null: false
    t.datetime "updated_at", null: false
  end

  create_table "state_file_az1099_r_followups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "income_source", default: 0, null: false
    t.datetime "updated_at", null: false
  end

  create_table "state_file_az_intakes", force: :cascade do |t|
    t.string "account_number"
    t.integer "account_type"
    t.integer "armed_forces_member", default: 0, null: false
    t.decimal "armed_forces_wages_amount", precision: 12, scale: 2
    t.string "bank_name"
    t.decimal "charitable_cash_amount", precision: 12, scale: 2
    t.integer "charitable_contributions", default: 0, null: false
    t.decimal "charitable_noncash_amount", precision: 12, scale: 2
    t.integer "consented_to_sms_terms", default: 0, null: false
    t.integer "consented_to_terms_and_conditions", default: 0, null: false
    t.integer "contact_preference", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.inet "current_sign_in_ip"
    t.string "current_step"
    t.date "date_electronic_withdrawal"
    t.datetime "df_data_import_failed_at"
    t.datetime "df_data_import_succeeded_at"
    t.datetime "df_data_imported_at"
    t.integer "eligibility_529_for_non_qual_expense", default: 0, null: false
    t.integer "eligibility_lived_in_state", default: 0, null: false
    t.integer "eligibility_married_filing_separately", default: 0, null: false
    t.integer "eligibility_out_of_state_income", default: 0, null: false
    t.citext "email_address"
    t.datetime "email_address_verified_at"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.decimal "extension_payments_amount", precision: 12, scale: 2
    t.integer "failed_attempts", default: 0, null: false
    t.string "federal_return_status"
    t.string "federal_submission_id"
    t.integer "has_prior_last_names", default: 0, null: false
    t.string "hashed_ssn"
    t.integer "household_excise_credit_claimed", default: 0, null: false
    t.decimal "household_excise_credit_claimed_amount", precision: 12, scale: 2
    t.datetime "last_sign_in_at"
    t.inet "last_sign_in_ip"
    t.string "locale", default: "en"
    t.datetime "locked_at"
    t.integer "made_az321_contributions", default: 0, null: false
    t.integer "made_az322_contributions", default: 0, null: false
    t.jsonb "message_tracker", default: {}
    t.integer "paid_extension_payments", default: 0, null: false
    t.integer "paid_federal_extension_payments", default: 0, null: false
    t.integer "payment_or_deposit_type", default: 0, null: false
    t.string "phone_number"
    t.datetime "phone_number_verified_at"
    t.date "primary_birth_date"
    t.integer "primary_esigned", default: 0, null: false
    t.datetime "primary_esigned_at"
    t.string "primary_first_name"
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.bigint "primary_state_id_id"
    t.string "primary_suffix"
    t.integer "primary_was_incarcerated", default: 0, null: false
    t.string "prior_last_names"
    t.text "raw_direct_file_data"
    t.jsonb "raw_direct_file_intake_data"
    t.string "referrer"
    t.string "routing_number"
    t.integer "sign_in_count", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "source"
    t.date "spouse_birth_date"
    t.integer "spouse_esigned", default: 0, null: false
    t.datetime "spouse_esigned_at"
    t.string "spouse_first_name"
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.bigint "spouse_state_id_id"
    t.string "spouse_suffix"
    t.integer "spouse_was_incarcerated", default: 0, null: false
    t.integer "tribal_member", default: 0, null: false
    t.decimal "tribal_wages_amount", precision: 12, scale: 2
    t.text "unfinished_intake_ids", default: [], array: true
    t.boolean "unsubscribed_from_email", default: false, null: false
    t.datetime "updated_at", null: false
    t.string "visitor_id"
    t.integer "was_incarcerated", default: 0, null: false
    t.integer "withdraw_amount"
    t.index ["created_at"], name: "index_state_file_az_intakes_on_created_at"
    t.index ["email_address"], name: "index_state_file_az_intakes_on_email_address"
    t.index ["hashed_ssn"], name: "index_state_file_az_intakes_on_hashed_ssn"
    t.index ["id"], name: "index_state_file_az_intakes_email_verified", where: "((email_address IS NOT NULL) AND (email_address_verified_at IS NOT NULL))"
    t.index ["id"], name: "index_state_file_az_intakes_phone_verified", where: "((phone_number IS NOT NULL) AND (phone_number_verified_at IS NOT NULL))"
    t.index ["primary_state_id_id"], name: "index_state_file_az_intakes_on_primary_state_id_id"
    t.index ["spouse_state_id_id"], name: "index_state_file_az_intakes_on_spouse_state_id_id"
  end

  create_table "state_file_dependents", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "ctc_qualifying"
    t.date "dob"
    t.integer "eic_disability", default: 0
    t.boolean "eic_qualifying"
    t.integer "eic_student", default: 0
    t.string "first_name"
    t.integer "id_has_grocery_credit_ineligible_months", default: 0, null: false
    t.integer "id_months_ineligible_for_grocery_credit"
    t.bigint "intake_id", null: false
    t.string "intake_type", null: false
    t.string "last_name"
    t.integer "md_did_not_have_health_insurance", default: 0, null: false
    t.string "middle_initial"
    t.integer "months_in_home"
    t.integer "needed_assistance", default: 0, null: false
    t.integer "nj_dependent_attends_accredited_program", default: 0, null: false
    t.integer "nj_dependent_enrolled_full_time", default: 0, null: false
    t.integer "nj_dependent_five_months_in_college", default: 0, null: false
    t.integer "nj_did_not_have_health_insurance", default: 0, null: false
    t.integer "nj_filer_pays_tuition_for_dependent", default: 0, null: false
    t.boolean "odc_qualifying"
    t.integer "passed_away", default: 0, null: false
    t.boolean "qualifying_child"
    t.string "relationship"
    t.string "ssn"
    t.string "suffix"
    t.datetime "updated_at", null: false
    t.index ["intake_type", "intake_id"], name: "index_state_file_dependents_on_intake"
  end

  create_table "state_file_efile_device_infos", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "device_id"
    t.string "event_type"
    t.bigint "intake_id", null: false
    t.string "intake_type", null: false
    t.inet "ip_address"
    t.datetime "updated_at", null: false
    t.index ["intake_type", "intake_id"], name: "index_state_file_efile_device_infos_on_intake"
  end

  create_table "state_file_id1099_r_followups", force: :cascade do |t|
    t.integer "civil_service_account_number", default: 0, null: false
    t.datetime "created_at", null: false
    t.integer "eligible_income_source", default: 0, null: false
    t.integer "firefighter_frf", default: 0, null: false
    t.integer "firefighter_persi", default: 0, null: false
    t.integer "income_source", default: 0, null: false
    t.integer "police_persi", default: 0, null: false
    t.integer "police_retirement_fund", default: 0, null: false
    t.datetime "updated_at", null: false
  end

  create_table "state_file_id_intakes", force: :cascade do |t|
    t.string "account_number"
    t.integer "account_type", default: 0, null: false
    t.decimal "american_red_cross_fund_donation", precision: 12, scale: 2
    t.string "bank_name"
    t.decimal "childrens_trust_fund_donation", precision: 12, scale: 2
    t.datetime "clicked_to_file_with_other_service_at"
    t.integer "consented_to_sms_terms", default: 0, null: false
    t.integer "consented_to_terms_and_conditions", default: 0, null: false
    t.integer "contact_preference", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.inet "current_sign_in_ip"
    t.string "current_step"
    t.date "date_electronic_withdrawal"
    t.datetime "df_data_import_failed_at"
    t.datetime "df_data_import_succeeded_at"
    t.datetime "df_data_imported_at"
    t.integer "donate_grocery_credit", default: 0, null: false
    t.integer "eligibility_emergency_rental_assistance", default: 0, null: false
    t.integer "eligibility_withdrew_msa_fthb", default: 0, null: false
    t.citext "email_address"
    t.datetime "email_address_verified_at"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.decimal "extension_payments_amount", precision: 12, scale: 2
    t.integer "failed_attempts", default: 0, null: false
    t.string "federal_return_status"
    t.string "federal_submission_id"
    t.decimal "food_bank_fund_donation", precision: 12, scale: 2
    t.decimal "guard_reserve_family_donation", precision: 12, scale: 2
    t.integer "has_health_insurance_premium", default: 0, null: false
    t.integer "has_unpaid_sales_use_tax", default: 0, null: false
    t.string "hashed_ssn"
    t.decimal "health_insurance_paid_amount", precision: 12, scale: 2
    t.integer "household_has_grocery_credit_ineligible_months", default: 0, null: false
    t.datetime "last_sign_in_at"
    t.inet "last_sign_in_ip"
    t.string "locale", default: "en"
    t.datetime "locked_at"
    t.jsonb "message_tracker", default: {}
    t.decimal "nongame_wildlife_fund_donation", precision: 12, scale: 2
    t.decimal "opportunity_scholarship_program_donation", precision: 12, scale: 2
    t.integer "paid_extension_payments", default: 0, null: false
    t.integer "paid_prior_year_refund_payments", default: 0, null: false
    t.integer "payment_or_deposit_type", default: 0, null: false
    t.string "phone_number"
    t.datetime "phone_number_verified_at"
    t.date "primary_birth_date"
    t.integer "primary_disabled", default: 0, null: false
    t.integer "primary_esigned", default: 0, null: false
    t.datetime "primary_esigned_at"
    t.string "primary_first_name"
    t.integer "primary_has_grocery_credit_ineligible_months", default: 0, null: false
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.integer "primary_months_ineligible_for_grocery_credit"
    t.bigint "primary_state_id_id"
    t.string "primary_suffix"
    t.decimal "prior_year_refund_payments_amount", precision: 12, scale: 2
    t.text "raw_direct_file_data"
    t.jsonb "raw_direct_file_intake_data"
    t.integer "received_id_public_assistance", default: 0, null: false
    t.string "referrer"
    t.string "routing_number"
    t.integer "sign_in_count", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "source"
    t.decimal "special_olympics_donation", precision: 12, scale: 2
    t.date "spouse_birth_date"
    t.integer "spouse_disabled", default: 0, null: false
    t.integer "spouse_esigned", default: 0, null: false
    t.datetime "spouse_esigned_at"
    t.string "spouse_first_name"
    t.integer "spouse_has_grocery_credit_ineligible_months", default: 0, null: false
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.integer "spouse_months_ineligible_for_grocery_credit"
    t.bigint "spouse_state_id_id"
    t.string "spouse_suffix"
    t.decimal "total_purchase_amount", precision: 12, scale: 2
    t.text "unfinished_intake_ids", default: [], array: true
    t.boolean "unsubscribed_from_email", default: false, null: false
    t.datetime "updated_at", null: false
    t.decimal "veterans_support_fund_donation", precision: 12, scale: 2
    t.string "visitor_id"
    t.integer "withdraw_amount"
    t.index ["created_at"], name: "index_state_file_id_intakes_on_created_at"
    t.index ["email_address"], name: "index_state_file_id_intakes_on_email_address"
    t.index ["hashed_ssn"], name: "index_state_file_id_intakes_on_hashed_ssn"
    t.index ["id"], name: "index_state_file_id_intakes_email_verified", where: "((email_address IS NOT NULL) AND (email_address_verified_at IS NOT NULL))"
    t.index ["id"], name: "index_state_file_id_intakes_phone_verified", where: "((phone_number IS NOT NULL) AND (phone_number_verified_at IS NOT NULL))"
    t.index ["primary_state_id_id"], name: "index_state_file_id_intakes_on_primary_state_id_id"
    t.index ["spouse_state_id_id"], name: "index_state_file_id_intakes_on_spouse_state_id_id"
  end

  create_table "state_file_md1099_r_followups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "income_source", default: 0, null: false
    t.integer "service_type", default: 0, null: false
    t.datetime "updated_at", null: false
  end

  create_table "state_file_md_intakes", force: :cascade do |t|
    t.string "account_holder_first_name"
    t.string "account_holder_last_name"
    t.string "account_holder_middle_initial"
    t.string "account_holder_suffix"
    t.string "account_number"
    t.integer "account_type", default: 0, null: false
    t.integer "authorize_sharing_of_health_insurance_info", default: 0, null: false
    t.integer "bank_authorization_confirmed", default: 0, null: false
    t.string "bank_name"
    t.string "city"
    t.integer "confirmed_permanent_address", default: 0, null: false
    t.integer "consented_to_sms_terms", default: 0, null: false
    t.integer "consented_to_terms_and_conditions", default: 0, null: false
    t.integer "contact_preference", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.inet "current_sign_in_ip"
    t.string "current_step"
    t.date "date_electronic_withdrawal"
    t.datetime "df_data_import_failed_at"
    t.datetime "df_data_import_succeeded_at"
    t.datetime "df_data_imported_at"
    t.integer "eligibility_filing_status_mfj", default: 0, null: false
    t.integer "eligibility_home_different_areas", default: 0, null: false
    t.integer "eligibility_homebuyer_withdrawal", default: 0, null: false
    t.integer "eligibility_homebuyer_withdrawal_mfj", default: 0, null: false
    t.integer "eligibility_lived_in_state", default: 0, null: false
    t.integer "eligibility_out_of_state_income", default: 0, null: false
    t.citext "email_address"
    t.datetime "email_address_verified_at"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.decimal "extension_payments_amount", precision: 12, scale: 2
    t.integer "failed_attempts", default: 0, null: false
    t.string "federal_return_status"
    t.string "federal_submission_id"
    t.integer "had_hh_member_without_health_insurance", default: 0, null: false
    t.integer "has_joint_account_holder", default: 0, null: false
    t.string "hashed_ssn"
    t.string "joint_account_holder_first_name"
    t.string "joint_account_holder_last_name"
    t.string "joint_account_holder_middle_initial"
    t.string "joint_account_holder_suffix"
    t.datetime "last_sign_in_at"
    t.inet "last_sign_in_ip"
    t.string "locale", default: "en"
    t.datetime "locked_at"
    t.jsonb "message_tracker", default: {}
    t.integer "paid_extension_payments", default: 0, null: false
    t.integer "payment_or_deposit_type", default: 0, null: false
    t.integer "permanent_address_outside_md", default: 0, null: false
    t.string "permanent_apartment"
    t.string "permanent_city"
    t.string "permanent_street"
    t.string "permanent_zip"
    t.string "phone_number"
    t.datetime "phone_number_verified_at"
    t.string "political_subdivision"
    t.date "primary_birth_date"
    t.integer "primary_did_not_have_health_insurance", default: 0, null: false
    t.integer "primary_disabled", default: 0, null: false
    t.integer "primary_esigned", default: 0, null: false
    t.datetime "primary_esigned_at"
    t.string "primary_first_name"
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.integer "primary_proof_of_disability_submitted", default: 0, null: false
    t.string "primary_signature"
    t.text "primary_signature_pin"
    t.decimal "primary_ssb_amount", precision: 12, scale: 2
    t.string "primary_ssn"
    t.bigint "primary_state_id_id"
    t.decimal "primary_student_loan_interest_ded_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.string "primary_suffix"
    t.text "raw_direct_file_data"
    t.jsonb "raw_direct_file_intake_data"
    t.string "referrer"
    t.string "residence_county"
    t.string "routing_number"
    t.integer "sign_in_count", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "source"
    t.date "spouse_birth_date"
    t.integer "spouse_did_not_have_health_insurance", default: 0, null: false
    t.integer "spouse_disabled", default: 0, null: false
    t.integer "spouse_esigned", default: 0, null: false
    t.datetime "spouse_esigned_at"
    t.string "spouse_first_name"
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.integer "spouse_proof_of_disability_submitted", default: 0, null: false
    t.text "spouse_signature_pin"
    t.decimal "spouse_ssb_amount", precision: 12, scale: 2
    t.string "spouse_ssn"
    t.bigint "spouse_state_id_id"
    t.decimal "spouse_student_loan_interest_ded_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.string "spouse_suffix"
    t.string "street_address"
    t.string "subdivision_code"
    t.text "unfinished_intake_ids", default: [], array: true
    t.boolean "unsubscribed_from_email", default: false, null: false
    t.datetime "updated_at", null: false
    t.string "visitor_id"
    t.decimal "withdraw_amount", precision: 12, scale: 2
    t.string "zip_code"
    t.index ["created_at"], name: "index_state_file_md_intakes_on_created_at"
    t.index ["email_address"], name: "index_state_file_md_intakes_on_email_address"
    t.index ["hashed_ssn"], name: "index_state_file_md_intakes_on_hashed_ssn"
    t.index ["id"], name: "index_state_file_md_intakes_email_verified", where: "((email_address IS NOT NULL) AND (email_address_verified_at IS NOT NULL))"
    t.index ["id"], name: "index_state_file_md_intakes_phone_verified", where: "((phone_number IS NOT NULL) AND (phone_number_verified_at IS NOT NULL))"
    t.index ["primary_state_id_id"], name: "index_state_file_md_intakes_on_primary_state_id_id"
    t.index ["spouse_state_id_id"], name: "index_state_file_md_intakes_on_spouse_state_id_id"
  end

  create_table "state_file_nc1099_r_followups", force: :cascade do |t|
    t.integer "bailey_settlement_at_least_five_years", default: 0, null: false
    t.integer "bailey_settlement_from_retirement_plan", default: 0, null: false
    t.datetime "created_at", null: false
    t.integer "income_source", default: 0, null: false
    t.integer "uniformed_services_qualifying_plan", default: 0, null: false
    t.integer "uniformed_services_retired", default: 0, null: false
    t.datetime "updated_at", null: false
  end

  create_table "state_file_nc_intakes", force: :cascade do |t|
    t.string "account_number"
    t.integer "account_type", default: 0, null: false
    t.string "bank_name"
    t.string "city"
    t.integer "consented_to_sms_terms", default: 0, null: false
    t.integer "consented_to_terms_and_conditions", default: 0, null: false
    t.integer "contact_preference", default: 0, null: false
    t.string "county_during_hurricane_helene"
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.inet "current_sign_in_ip"
    t.string "current_step"
    t.date "date_electronic_withdrawal"
    t.datetime "df_data_import_failed_at"
    t.datetime "df_data_import_succeeded_at"
    t.datetime "df_data_imported_at"
    t.integer "eligibility_ed_loan_cancelled", default: 0, null: false
    t.integer "eligibility_ed_loan_emp_payment", default: 0, null: false
    t.integer "eligibility_lived_in_state", default: 0, null: false
    t.integer "eligibility_out_of_state_income", default: 0, null: false
    t.integer "eligibility_withdrew_529", default: 0, null: false
    t.citext "email_address"
    t.datetime "email_address_verified_at"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.decimal "extension_payments_amount", precision: 12, scale: 2
    t.integer "failed_attempts", default: 0, null: false
    t.string "federal_return_status"
    t.string "federal_submission_id"
    t.string "hashed_ssn"
    t.datetime "last_sign_in_at"
    t.inet "last_sign_in_ip"
    t.string "locale", default: "en"
    t.datetime "locked_at"
    t.jsonb "message_tracker", default: {}
    t.integer "moved_after_hurricane_helene", default: 0, null: false
    t.integer "out_of_country", default: 0, null: false
    t.integer "paid_extension_payments", default: 0, null: false
    t.integer "paid_federal_extension_payments", default: 0, null: false
    t.integer "payment_or_deposit_type", default: 0, null: false
    t.string "phone_number"
    t.datetime "phone_number_verified_at"
    t.date "primary_birth_date"
    t.integer "primary_esigned", default: 0, null: false
    t.datetime "primary_esigned_at", precision: nil
    t.string "primary_first_name"
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.bigint "primary_state_id_id"
    t.string "primary_suffix"
    t.integer "primary_veteran", default: 0, null: false
    t.text "raw_direct_file_data"
    t.jsonb "raw_direct_file_intake_data"
    t.string "referrer"
    t.string "residence_county"
    t.string "routing_number"
    t.decimal "sales_use_tax", precision: 12, scale: 2
    t.integer "sales_use_tax_calculation_method", default: 0, null: false
    t.integer "sign_in_count", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "source"
    t.date "spouse_birth_date"
    t.integer "spouse_death_year"
    t.integer "spouse_esigned", default: 0, null: false
    t.datetime "spouse_esigned_at", precision: nil
    t.string "spouse_first_name"
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.bigint "spouse_state_id_id"
    t.string "spouse_suffix"
    t.integer "spouse_veteran", default: 0, null: false
    t.string "ssn"
    t.string "street_address"
    t.integer "tribal_member", default: 0, null: false
    t.decimal "tribal_wages_amount", precision: 12, scale: 2
    t.text "unfinished_intake_ids", default: [], array: true
    t.boolean "unsubscribed_from_email", default: false, null: false
    t.integer "untaxed_out_of_state_purchases", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "visitor_id"
    t.integer "withdraw_amount"
    t.string "zip_code"
    t.index ["created_at"], name: "index_state_file_nc_intakes_on_created_at"
    t.index ["hashed_ssn"], name: "index_state_file_nc_intakes_on_hashed_ssn"
    t.index ["id"], name: "index_state_file_nc_intakes_email_verified", where: "((email_address IS NOT NULL) AND (email_address_verified_at IS NOT NULL))"
    t.index ["id"], name: "index_state_file_nc_intakes_phone_verified", where: "((phone_number IS NOT NULL) AND (phone_number_verified_at IS NOT NULL))"
    t.index ["primary_state_id_id"], name: "index_state_file_nc_intakes_on_primary_state_id_id"
    t.index ["spouse_state_id_id"], name: "index_state_file_nc_intakes_on_spouse_state_id_id"
  end

  create_table "state_file_nj1099_r_followups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "income_source", default: 0, null: false
    t.datetime "updated_at", null: false
  end

  create_table "state_file_nj_analytics", force: :cascade do |t|
    t.integer "NJ1040_LINE_12_COUNT", default: 0, null: false
    t.integer "NJ1040_LINE_15", default: 0, null: false
    t.integer "NJ1040_LINE_16A", default: 0, null: false
    t.integer "NJ1040_LINE_16B", default: 0, null: false
    t.integer "NJ1040_LINE_20A", default: 0, null: false
    t.integer "NJ1040_LINE_20B", default: 0, null: false
    t.integer "NJ1040_LINE_28A", default: 0, null: false
    t.integer "NJ1040_LINE_28B", default: 0, null: false
    t.integer "NJ1040_LINE_28C", default: 0, null: false
    t.integer "NJ1040_LINE_29", default: 0, null: false
    t.integer "NJ1040_LINE_31", default: 0, null: false
    t.integer "NJ1040_LINE_41", default: 0, null: false
    t.integer "NJ1040_LINE_42", default: 0, null: false
    t.integer "NJ1040_LINE_43", default: 0, null: false
    t.integer "NJ1040_LINE_51", default: 0, null: false
    t.integer "NJ1040_LINE_56", default: 0, null: false
    t.integer "NJ1040_LINE_58", default: 0, null: false
    t.boolean "NJ1040_LINE_58_IRS"
    t.integer "NJ1040_LINE_59", default: 0, null: false
    t.integer "NJ1040_LINE_61", default: 0, null: false
    t.integer "NJ1040_LINE_64", default: 0, null: false
    t.integer "NJ1040_LINE_65", default: 0, null: false
    t.integer "NJ1040_LINE_65_DEPENDENTS", default: 0, null: false
    t.boolean "NJ1040_LINE_7_SELF"
    t.boolean "NJ1040_LINE_7_SPOUSE"
    t.boolean "NJ1040_LINE_8_SELF"
    t.boolean "NJ1040_LINE_8_SPOUSE"
    t.boolean "claimed_as_dep"
    t.datetime "created_at", null: false
    t.bigint "state_file_nj_intake_id", null: false
    t.datetime "updated_at", null: false
    t.index ["state_file_nj_intake_id"], name: "index_state_file_nj_analytics_on_state_file_nj_intake_id"
  end

  create_table "state_file_nj_intakes", force: :cascade do |t|
    t.string "account_number"
    t.integer "account_type", default: 0, null: false
    t.string "bank_name"
    t.integer "claimed_as_dep"
    t.integer "claimed_as_eitc_qualifying_child", default: 0, null: false
    t.integer "confirmed_w2_ids", default: [], array: true
    t.integer "consented_to_sms_terms", default: 0, null: false
    t.integer "consented_to_terms_and_conditions", default: 0, null: false
    t.integer "contact_preference", default: 0, null: false
    t.string "county"
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.inet "current_sign_in_ip"
    t.string "current_step"
    t.date "date_electronic_withdrawal"
    t.datetime "df_data_import_failed_at"
    t.datetime "df_data_import_succeeded_at"
    t.datetime "df_data_imported_at"
    t.integer "eligibility_all_members_health_insurance", default: 0, null: false
    t.integer "eligibility_lived_in_state", default: 0, null: false
    t.integer "eligibility_out_of_state_income", default: 0, null: false
    t.integer "eligibility_retirement_warning_continue", default: 0
    t.citext "email_address"
    t.datetime "email_address_verified_at"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.decimal "estimated_tax_payments", precision: 12, scale: 2
    t.decimal "extension_payments", precision: 12, scale: 2
    t.integer "failed_attempts", default: 0, null: false
    t.integer "fed_taxable_income"
    t.integer "fed_wages"
    t.string "federal_return_status"
    t.string "federal_submission_id"
    t.integer "has_estimated_payments", default: 0, null: false
    t.string "hashed_ssn"
    t.integer "homeowner_home_subject_to_property_taxes", default: 0, null: false
    t.integer "homeowner_main_home_multi_unit", default: 0, null: false
    t.integer "homeowner_main_home_multi_unit_max_four_one_commercial", default: 0, null: false
    t.integer "homeowner_more_than_one_main_home_in_nj", default: 0, null: false
    t.integer "homeowner_same_home_spouse", default: 0, null: false
    t.integer "homeowner_shared_ownership_not_spouse", default: 0, null: false
    t.integer "household_rent_own", default: 0, null: false
    t.datetime "last_sign_in_at"
    t.inet "last_sign_in_ip"
    t.string "locale", default: "en"
    t.datetime "locked_at"
    t.decimal "medical_expenses", precision: 12, scale: 2
    t.jsonb "message_tracker", default: {}
    t.string "municipality_code"
    t.string "municipality_name"
    t.decimal "overpayments", precision: 12, scale: 2
    t.integer "paid_federal_extension_payments", default: 0, null: false
    t.integer "payment_or_deposit_type", default: 0, null: false
    t.string "permanent_apartment"
    t.string "permanent_city"
    t.string "permanent_street"
    t.string "permanent_zip"
    t.string "phone_number"
    t.datetime "phone_number_verified_at"
    t.date "primary_birth_date"
    t.integer "primary_contribution_gubernatorial_elections", default: 0, null: false
    t.integer "primary_disabled", default: 0, null: false
    t.integer "primary_esigned", default: 0, null: false
    t.datetime "primary_esigned_at"
    t.string "primary_first_name"
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.string "primary_signature"
    t.text "primary_signature_pin"
    t.string "primary_ssn"
    t.bigint "primary_state_id_id"
    t.string "primary_suffix"
    t.integer "primary_veteran", default: 0, null: false
    t.decimal "property_tax_paid", precision: 12, scale: 2
    t.text "raw_direct_file_data"
    t.jsonb "raw_direct_file_intake_data"
    t.string "referrer"
    t.decimal "rent_paid", precision: 12, scale: 2
    t.string "routing_number"
    t.decimal "sales_use_tax", precision: 12, scale: 2
    t.integer "sales_use_tax_calculation_method", default: 0, null: false
    t.integer "sign_in_count", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "source"
    t.date "spouse_birth_date"
    t.integer "spouse_claimed_as_eitc_qualifying_child", default: 0, null: false
    t.integer "spouse_contribution_gubernatorial_elections", default: 0, null: false
    t.integer "spouse_death_year"
    t.integer "spouse_disabled", default: 0, null: false
    t.integer "spouse_esigned", default: 0, null: false
    t.datetime "spouse_esigned_at"
    t.string "spouse_first_name"
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.text "spouse_signature_pin"
    t.string "spouse_ssn"
    t.bigint "spouse_state_id_id"
    t.string "spouse_suffix"
    t.integer "spouse_veteran", default: 0, null: false
    t.integer "tenant_access_kitchen_bath", default: 0, null: false
    t.integer "tenant_building_multi_unit", default: 0, null: false
    t.integer "tenant_home_subject_to_property_taxes", default: 0, null: false
    t.integer "tenant_more_than_one_main_home_in_nj", default: 0, null: false
    t.integer "tenant_same_home_spouse", default: 0, null: false
    t.integer "tenant_shared_rent_not_spouse", default: 0, null: false
    t.text "unfinished_intake_ids", default: [], array: true
    t.boolean "unsubscribed_from_email", default: false, null: false
    t.integer "untaxed_out_of_state_purchases", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "visitor_id"
    t.integer "withdraw_amount"
    t.index ["created_at"], name: "index_state_file_nj_intakes_on_created_at"
    t.index ["email_address"], name: "index_state_file_nj_intakes_on_email_address"
    t.index ["hashed_ssn"], name: "index_state_file_nj_intakes_on_hashed_ssn"
    t.index ["id"], name: "index_state_file_nj_intakes_email_verified", where: "((email_address IS NOT NULL) AND (email_address_verified_at IS NOT NULL))"
    t.index ["id"], name: "index_state_file_nj_intakes_phone_verified", where: "((phone_number IS NOT NULL) AND (phone_number_verified_at IS NOT NULL))"
    t.index ["primary_state_id_id"], name: "index_state_file_nj_intakes_on_primary_state_id_id"
    t.index ["spouse_state_id_id"], name: "index_state_file_nj_intakes_on_spouse_state_id_id"
  end

  create_table "state_file_nj_staff_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "state_file_notification_emails", force: :cascade do |t|
    t.string "body", null: false
    t.datetime "created_at", null: false
    t.bigint "data_source_id"
    t.string "data_source_type"
    t.string "mailgun_status", default: "sending"
    t.string "message_id"
    t.datetime "sent_at", precision: nil
    t.string "subject", null: false
    t.string "to", null: false
    t.datetime "updated_at", null: false
    t.index ["data_source_type", "data_source_id"], name: "index_state_file_notification_emails_on_data_source"
  end

  create_table "state_file_notification_text_messages", force: :cascade do |t|
    t.string "body", null: false
    t.datetime "created_at", null: false
    t.bigint "data_source_id"
    t.string "data_source_type"
    t.string "error_code"
    t.datetime "sent_at"
    t.string "to_phone_number", null: false
    t.string "twilio_sid"
    t.string "twilio_status"
    t.datetime "updated_at", null: false
    t.index ["data_source_type", "data_source_id"], name: "index_state_file_notification_text_messages_on_data_source"
  end

  create_table "state_file_ny_intakes", force: :cascade do |t|
    t.string "account_number"
    t.integer "account_type", default: 0, null: false
    t.string "bank_name"
    t.integer "confirmed_permanent_address", default: 0, null: false
    t.integer "confirmed_third_party_designee", default: 0, null: false
    t.integer "consented_to_sms_terms", default: 0, null: false
    t.integer "consented_to_terms_and_conditions", default: 0, null: false
    t.integer "contact_preference", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.inet "current_sign_in_ip"
    t.string "current_step"
    t.date "date_electronic_withdrawal"
    t.datetime "df_data_import_failed_at"
    t.datetime "df_data_import_succeeded_at"
    t.datetime "df_data_imported_at"
    t.integer "eligibility_lived_in_state", default: 0, null: false
    t.integer "eligibility_out_of_state_income", default: 0, null: false
    t.integer "eligibility_part_year_nyc_resident", default: 0, null: false
    t.integer "eligibility_withdrew_529", default: 0, null: false
    t.integer "eligibility_yonkers", default: 0, null: false
    t.citext "email_address"
    t.datetime "email_address_verified_at"
    t.integer "email_notification_opt_in", default: 0, null: false
    t.integer "failed_attempts", default: 0, null: false
    t.string "federal_return_status"
    t.string "federal_submission_id"
    t.string "hashed_ssn"
    t.integer "household_cash_assistance"
    t.integer "household_ny_additions"
    t.integer "household_other_income"
    t.integer "household_own_assessments"
    t.integer "household_own_propety_tax"
    t.integer "household_rent_adjustments"
    t.integer "household_rent_amount"
    t.integer "household_rent_own", default: 0, null: false
    t.integer "household_ssi"
    t.datetime "last_sign_in_at"
    t.inet "last_sign_in_ip"
    t.string "locale", default: "en"
    t.datetime "locked_at"
    t.string "mailing_country"
    t.string "mailing_state"
    t.jsonb "message_tracker", default: {}
    t.integer "nursing_home", default: 0, null: false
    t.string "ny_mailing_apartment"
    t.string "ny_mailing_city"
    t.string "ny_mailing_street"
    t.string "ny_mailing_zip"
    t.integer "nyc_maintained_home", default: 0, null: false
    t.integer "nyc_residency", default: 0, null: false
    t.integer "occupied_residence", default: 0, null: false
    t.integer "payment_or_deposit_type", default: 0, null: false
    t.integer "permanent_address_outside_ny", default: 0, null: false
    t.string "permanent_apartment"
    t.string "permanent_city"
    t.string "permanent_street"
    t.string "permanent_zip"
    t.string "phone_number"
    t.datetime "phone_number_verified_at"
    t.date "primary_birth_date"
    t.string "primary_email"
    t.integer "primary_esigned", default: 0, null: false
    t.datetime "primary_esigned_at"
    t.string "primary_first_name"
    t.string "primary_last_name"
    t.string "primary_middle_initial"
    t.string "primary_signature"
    t.bigint "primary_state_id_id"
    t.string "primary_suffix"
    t.integer "property_over_limit", default: 0, null: false
    t.integer "public_housing", default: 0, null: false
    t.text "raw_direct_file_data"
    t.jsonb "raw_direct_file_intake_data"
    t.string "referrer"
    t.string "residence_county"
    t.string "routing_number"
    t.integer "sales_use_tax"
    t.integer "sales_use_tax_calculation_method", default: 0, null: false
    t.string "school_district"
    t.integer "school_district_id"
    t.integer "school_district_number"
    t.integer "sign_in_count", default: 0, null: false
    t.integer "sms_notification_opt_in", default: 0, null: false
    t.string "source"
    t.date "spouse_birth_date"
    t.integer "spouse_esigned", default: 0, null: false
    t.datetime "spouse_esigned_at"
    t.string "spouse_first_name"
    t.string "spouse_last_name"
    t.string "spouse_middle_initial"
    t.string "spouse_signature"
    t.bigint "spouse_state_id_id"
    t.string "spouse_suffix"
    t.text "unfinished_intake_ids", default: [], array: true
    t.boolean "unsubscribed_from_email", default: false, null: false
    t.integer "untaxed_out_of_state_purchases", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "visitor_id"
    t.integer "withdraw_amount"
    t.index ["email_address"], name: "index_state_file_ny_intakes_on_email_address"
    t.index ["hashed_ssn"], name: "index_state_file_ny_intakes_on_hashed_ssn"
    t.index ["primary_state_id_id"], name: "index_state_file_ny_intakes_on_primary_state_id_id"
    t.index ["spouse_state_id_id"], name: "index_state_file_ny_intakes_on_spouse_state_id_id"
  end

  create_table "state_file_w2s", force: :cascade do |t|
    t.decimal "box14_fli", precision: 12, scale: 2
    t.decimal "box14_stpickup", precision: 12, scale: 2
    t.decimal "box14_ui_hc_wd", precision: 12, scale: 2
    t.decimal "box14_ui_wf_swf", precision: 12, scale: 2
    t.datetime "created_at", null: false
    t.string "employee_name"
    t.string "employee_ssn"
    t.string "employer_ein"
    t.string "employer_name"
    t.string "employer_state_id_num"
    t.decimal "local_income_tax_amount", precision: 12, scale: 2
    t.decimal "local_wages_and_tips_amount", precision: 12, scale: 2
    t.string "locality_nm"
    t.bigint "state_file_intake_id"
    t.string "state_file_intake_type"
    t.decimal "state_income_tax_amount", precision: 12, scale: 2
    t.decimal "state_wages_amount", precision: 12, scale: 2
    t.datetime "updated_at", null: false
    t.integer "w2_index"
    t.decimal "wages", precision: 12, scale: 2
    t.index ["state_file_intake_type", "state_file_intake_id"], name: "index_state_file_w2s_on_state_file_intake"
  end

  create_table "state_ids", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "expiration_date"
    t.string "first_three_doc_num"
    t.string "id_number"
    t.integer "id_type", default: 0, null: false
    t.date "issue_date"
    t.boolean "non_expiring", default: false
    t.string "state"
    t.datetime "updated_at", null: false
  end

  create_table "state_routing_fractions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "org_level_routing_enabled"
    t.float "routing_fraction", default: 0.0, null: false
    t.bigint "state_routing_target_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["state_routing_target_id"], name: "index_state_routing_fractions_on_state_routing_target_id"
    t.index ["vita_partner_id"], name: "index_state_routing_fractions_on_vita_partner_id"
  end

  create_table "state_routing_targets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "state_abbreviation", null: false
    t.bigint "target_id", null: false
    t.string "target_type", null: false
    t.datetime "updated_at", null: false
    t.index ["target_type", "target_id"], name: "index_state_routing_targets_on_target"
  end

  create_table "system_notes", force: :cascade do |t|
    t.text "body"
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.jsonb "data"
    t.string "type"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["client_id"], name: "index_system_notes_on_client_id"
    t.index ["user_id"], name: "index_system_notes_on_user_id"
  end

  create_table "tax_return_assignments", force: :cascade do |t|
    t.bigint "assigner_id"
    t.datetime "created_at", null: false
    t.bigint "tax_return_id", null: false
    t.datetime "updated_at", null: false
    t.index ["assigner_id"], name: "index_tax_return_assignments_on_assigner_id"
    t.index ["tax_return_id"], name: "index_tax_return_assignments_on_tax_return_id"
  end

  create_table "tax_return_selection_tax_returns", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "tax_return_id", null: false
    t.bigint "tax_return_selection_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tax_return_id"], name: "index_trstr_on_tax_return_id"
    t.index ["tax_return_selection_id"], name: "index_trstr_on_tax_return_selection_id"
  end

  create_table "tax_return_selections", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "tax_return_transitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}
    t.boolean "most_recent", null: false
    t.integer "sort_key", null: false
    t.integer "tax_return_id", null: false
    t.string "to_state", null: false
    t.datetime "updated_at", null: false
    t.index ["tax_return_id", "most_recent"], name: "index_tax_return_transitions_parent_most_recent", unique: true, where: "most_recent"
    t.index ["tax_return_id", "sort_key"], name: "index_tax_return_transitions_parent_sort", unique: true
    t.index ["to_state", "created_at"], name: "index_tax_return_transitions_on_to_state_and_created_at"
  end

  create_table "tax_returns", force: :cascade do |t|
    t.bigint "assigned_user_id"
    t.integer "certification_level"
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.string "current_state", default: "intake_before_consent"
    t.integer "filing_status"
    t.text "filing_status_note"
    t.boolean "internal_efile", default: false, null: false
    t.boolean "is_ctc", default: false
    t.boolean "is_hsa"
    t.string "primary_signature"
    t.datetime "primary_signed_at", precision: nil
    t.inet "primary_signed_ip"
    t.datetime "ready_for_prep_at", precision: nil
    t.integer "service_type", default: 0
    t.string "spouse_signature"
    t.datetime "spouse_signed_at", precision: nil
    t.inet "spouse_signed_ip"
    t.datetime "updated_at", null: false
    t.integer "year", null: false
    t.index ["assigned_user_id"], name: "index_tax_returns_on_assigned_user_id"
    t.index ["client_id"], name: "index_tax_returns_on_client_id"
    t.index ["current_state"], name: "index_tax_returns_on_current_state"
    t.index ["year", "client_id"], name: "index_tax_returns_on_year_and_client_id", unique: true
    t.index ["year"], name: "index_tax_returns_on_year"
  end

  create_table "team_member_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "team_member_roles_vita_partners", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "team_member_role_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.index ["team_member_role_id"], name: "index_team_member_roles_vita_partners_on_team_member_role_id"
    t.index ["vita_partner_id"], name: "index_team_member_roles_vita_partners_on_vita_partner_id"
  end

  create_table "text_message_access_tokens", force: :cascade do |t|
    t.bigint "client_id"
    t.datetime "created_at", null: false
    t.string "sms_phone_number", null: false
    t.string "token", null: false
    t.string "token_type", default: "link"
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_text_message_access_tokens_on_client_id"
    t.index ["sms_phone_number"], name: "index_text_message_access_tokens_on_sms_phone_number"
    t.index ["token"], name: "index_text_message_access_tokens_on_token"
  end

  create_table "text_message_login_requests", force: :cascade do |t|
    t.bigint "text_message_access_token_id", null: false
    t.string "twilio_sid"
    t.string "twilio_status"
    t.string "visitor_id", null: false
    t.index ["text_message_access_token_id"], name: "text_message_login_request_access_token_id"
    t.index ["twilio_sid"], name: "index_text_message_login_requests_on_twilio_sid"
    t.index ["visitor_id"], name: "index_text_message_login_requests_on_visitor_id"
  end

  create_table "triages", force: :cascade do |t|
    t.integer "assistance_in_person", default: 0, null: false
    t.integer "assistance_phone_review_english", default: 0, null: false
    t.integer "assistance_phone_review_non_english", default: 0, null: false
    t.datetime "created_at", null: false
    t.integer "doc_type", default: 0, null: false
    t.integer "filed_2018", default: 0, null: false
    t.integer "filed_2019", default: 0, null: false
    t.integer "filed_2020", default: 0, null: false
    t.integer "filed_2021", default: 0, null: false
    t.integer "filing_status", default: 0, null: false
    t.integer "id_type", default: 0, null: false
    t.integer "income_level", default: 0, null: false
    t.integer "income_type_farm", default: 0, null: false
    t.integer "income_type_rent", default: 0, null: false
    t.bigint "intake_id"
    t.string "locale"
    t.string "referrer"
    t.string "source"
    t.datetime "updated_at", null: false
    t.string "visitor_id"
    t.index ["intake_id"], name: "index_triages_on_intake_id"
  end

  create_table "user_notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "notifiable_id"
    t.string "notifiable_type"
    t.boolean "read", default: false, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["notifiable_type", "notifiable_id"], name: "index_user_notifications_on_notifiable_type_and_notifiable_id"
    t.index ["user_id"], name: "index_user_notifications_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.integer "client_assignments_notification", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at", precision: nil
    t.string "current_sign_in_ip"
    t.integer "document_upload_notification", default: 0, null: false
    t.citext "email", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "external_provider"
    t.string "external_uid"
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "high_quality_password_as_of"
    t.datetime "invitation_accepted_at", precision: nil
    t.datetime "invitation_created_at", precision: nil
    t.integer "invitation_limit"
    t.datetime "invitation_sent_at", precision: nil
    t.string "invitation_token"
    t.integer "invitations_count", default: 0
    t.bigint "invited_by_id"
    t.datetime "last_sign_in_at", precision: nil
    t.string "last_sign_in_ip"
    t.datetime "locked_at", precision: nil
    t.string "name"
    t.integer "new_client_message_notification", default: 0, null: false
    t.string "phone_number"
    t.datetime "reset_password_sent_at", precision: nil
    t.string "reset_password_token"
    t.bigint "role_id", null: false
    t.string "role_type", null: false
    t.boolean "should_enforce_strong_password", default: false, null: false
    t.integer "sign_in_count", default: 0, null: false
    t.integer "signed_8879_notification", default: 0, null: false
    t.datetime "suspended_at", precision: nil
    t.integer "tagged_in_note_notification", default: 0, null: false
    t.string "timezone", default: "America/New_York", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["invitation_token"], name: "index_users_on_invitation_token", unique: true
    t.index ["invitations_count"], name: "index_users_on_invitations_count"
    t.index ["invited_by_id"], name: "index_users_on_invited_by_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role_type", "role_id"], name: "index_users_on_role_type_and_role_id", unique: true
  end

  create_table "verification_attempt_transitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}
    t.boolean "most_recent", null: false
    t.integer "sort_key", null: false
    t.string "to_state", null: false
    t.datetime "updated_at", null: false
    t.integer "verification_attempt_id", null: false
    t.index ["verification_attempt_id", "most_recent"], name: "index_verification_attempt_transitions_parent_most_recent", unique: true, where: "most_recent"
    t.index ["verification_attempt_id", "sort_key"], name: "index_verification_attempt_transitions_parent_sort", unique: true
  end

  create_table "verification_attempts", force: :cascade do |t|
    t.text "client_bypass_request"
    t.bigint "client_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["client_id"], name: "index_verification_attempts_on_client_id"
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.text "object"
    t.text "object_changes"
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  create_table "vita_partner_zip_codes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "vita_partner_id", null: false
    t.string "zip_code", null: false
    t.index ["vita_partner_id"], name: "index_vita_partner_zip_codes_on_vita_partner_id"
    t.index ["zip_code"], name: "index_vita_partner_zip_codes_on_zip_code"
  end

  create_table "vita_partners", force: :cascade do |t|
    t.boolean "accepts_itin_applicants", default: false
    t.boolean "allows_greeters"
    t.boolean "archived", default: false
    t.integer "capacity_limit"
    t.bigint "coalition_id"
    t.datetime "created_at", null: false
    t.string "logo_path"
    t.citext "name", null: false
    t.boolean "national_overflow_location", default: false
    t.bigint "parent_organization_id"
    t.boolean "processes_ctc", default: false
    t.boolean "show_smartscan_ui"
    t.string "timezone", default: "America/New_York"
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.index ["coalition_id"], name: "index_vita_partners_on_coalition_id"
    t.index ["parent_organization_id", "name", "coalition_id"], name: "index_vita_partners_on_parent_name_and_coalition", unique: true
    t.index ["parent_organization_id"], name: "index_vita_partners_on_parent_organization_id"
  end

  create_table "vita_providers", force: :cascade do |t|
    t.string "appointment_info"
    t.boolean "archived", default: false, null: false
    t.geography "coordinates", limit: {srid: 4326, type: "st_point", geographic: true}
    t.datetime "created_at", precision: nil
    t.string "dates"
    t.string "details"
    t.string "hours"
    t.string "irs_id", null: false
    t.string "languages"
    t.bigint "last_scrape_id"
    t.string "name"
    t.datetime "updated_at", precision: nil
    t.index ["irs_id"], name: "index_vita_providers_on_irs_id", unique: true
    t.index ["last_scrape_id"], name: "index_vita_providers_on_last_scrape_id"
  end

  create_table "w2_box14s", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "other_amount", precision: 12, scale: 2
    t.string "other_description"
    t.datetime "updated_at", null: false
    t.bigint "w2_id", null: false
    t.index ["w2_id"], name: "index_w2_box14s_on_w2_id"
  end

  create_table "w2_state_fields_groups", force: :cascade do |t|
    t.string "box15_employer_state_id_number"
    t.string "box15_state"
    t.decimal "box16_state_wages", precision: 12, scale: 2
    t.decimal "box17_state_income_tax", precision: 12, scale: 2
    t.decimal "box18_local_wages", precision: 12, scale: 2
    t.decimal "box19_local_income_tax", precision: 12, scale: 2
    t.string "box20_locality_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "w2_id", null: false
    t.index ["w2_id"], name: "index_w2_state_fields_groups_on_w2_id"
  end

  create_table "w2s", force: :cascade do |t|
    t.decimal "box10_dependent_care_benefits", precision: 12, scale: 2
    t.decimal "box11_nonqualified_plans", precision: 12, scale: 2
    t.string "box12a_code"
    t.decimal "box12a_value", precision: 12, scale: 2
    t.string "box12b_code"
    t.decimal "box12b_value", precision: 12, scale: 2
    t.string "box12c_code"
    t.decimal "box12c_value", precision: 12, scale: 2
    t.string "box12d_code"
    t.decimal "box12d_value", precision: 12, scale: 2
    t.integer "box13_retirement_plan", default: 0
    t.integer "box13_statutory_employee", default: 0
    t.integer "box13_third_party_sick_pay", default: 0
    t.decimal "box3_social_security_wages", precision: 12, scale: 2
    t.decimal "box4_social_security_tax_withheld", precision: 12, scale: 2
    t.decimal "box5_medicare_wages_and_tip_amount", precision: 12, scale: 2
    t.decimal "box6_medicare_tax_withheld", precision: 12, scale: 2
    t.decimal "box7_social_security_tips_amount", precision: 12, scale: 2
    t.decimal "box8_allocated_tips", precision: 12, scale: 2
    t.string "box_d_control_number"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.string "creation_token"
    t.integer "employee", default: 0, null: false
    t.string "employee_city"
    t.string "employee_state"
    t.string "employee_street_address"
    t.string "employee_zip_code"
    t.string "employer_city"
    t.string "employer_ein"
    t.string "employer_name"
    t.string "employer_state"
    t.string "employer_street_address"
    t.string "employer_zip_code"
    t.decimal "federal_income_tax_withheld", precision: 12, scale: 2
    t.bigint "intake_id"
    t.datetime "updated_at", null: false
    t.decimal "wages_amount", precision: 12, scale: 2
    t.index ["creation_token"], name: "index_w2s_on_creation_token"
    t.index ["intake_id"], name: "index_w2s_on_intake_id"
  end

  add_foreign_key "access_logs", "users"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_toggles", "users"
  add_foreign_key "analytics_events", "clients"
  add_foreign_key "archived_bank_accounts_2021", "archived_intakes_2021"
  add_foreign_key "archived_dependents_2021", "archived_intakes_2021"
  add_foreign_key "archived_intakes_2021", "clients"
  add_foreign_key "archived_intakes_2021", "vita_partners"
  add_foreign_key "bank_accounts", "intakes"
  add_foreign_key "bulk_action_notifications", "tax_return_selections"
  add_foreign_key "bulk_client_flag_updates", "tax_return_selections"
  add_foreign_key "bulk_client_message_outgoing_emails", "bulk_client_messages"
  add_foreign_key "bulk_client_message_outgoing_emails", "outgoing_emails"
  add_foreign_key "bulk_client_message_outgoing_text_messages", "bulk_client_messages"
  add_foreign_key "bulk_client_message_outgoing_text_messages", "outgoing_text_messages"
  add_foreign_key "bulk_client_messages", "tax_return_selections"
  add_foreign_key "bulk_client_notes", "tax_return_selections"
  add_foreign_key "bulk_client_organization_updates", "tax_return_selections"
  add_foreign_key "bulk_client_organization_updates", "vita_partners"
  add_foreign_key "bulk_message_csvs", "tax_return_selections"
  add_foreign_key "bulk_message_csvs", "users"
  add_foreign_key "bulk_signup_message_outgoing_message_statuses", "bulk_signup_messages"
  add_foreign_key "bulk_signup_message_outgoing_message_statuses", "outgoing_message_statuses"
  add_foreign_key "bulk_signup_messages", "signup_selections"
  add_foreign_key "bulk_signup_messages", "users"
  add_foreign_key "bulk_tax_return_updates", "tax_return_selections"
  add_foreign_key "bulk_tax_return_updates", "users", column: "assigned_user_id"
  add_foreign_key "campaign_emails", "campaign_contacts"
  add_foreign_key "campaign_sms", "campaign_contacts"
  add_foreign_key "client_interactions", "clients"
  add_foreign_key "clients", "vita_partners"
  add_foreign_key "coalition_lead_roles", "coalitions"
  add_foreign_key "dependents", "intakes"
  add_foreign_key "doc_assessment_feedbacks", "doc_assessments"
  add_foreign_key "doc_assessment_feedbacks", "users"
  add_foreign_key "doc_assessment_reviews", "doc_assessments"
  add_foreign_key "doc_assessment_reviews", "users"
  add_foreign_key "doc_assessments", "documents"
  add_foreign_key "documents", "clients"
  add_foreign_key "documents", "documents_requests"
  add_foreign_key "documents", "tax_returns"
  add_foreign_key "documents_requests", "clients"
  add_foreign_key "ds_click_histories", "clients"
  add_foreign_key "efile_security_informations", "clients"
  add_foreign_key "efile_security_informations", "efile_submissions"
  add_foreign_key "efile_submission_transitions", "efile_submissions"
  add_foreign_key "experiment_vita_partners", "experiments"
  add_foreign_key "experiment_vita_partners", "vita_partners"
  add_foreign_key "faq_items", "faq_categories"
  add_foreign_key "faq_question_group_items", "faq_items"
  add_foreign_key "greeter_coalition_join_records", "coalitions"
  add_foreign_key "greeter_coalition_join_records", "greeter_roles"
  add_foreign_key "greeter_organization_join_records", "greeter_roles"
  add_foreign_key "greeter_organization_join_records", "vita_partners"
  add_foreign_key "incoming_text_messages", "clients"
  add_foreign_key "intake_archives", "intakes", column: "id"
  add_foreign_key "intakes", "clients"
  add_foreign_key "intakes", "drivers_licenses", column: "primary_drivers_license_id"
  add_foreign_key "intakes", "drivers_licenses", column: "spouse_drivers_license_id"
  add_foreign_key "intakes", "intakes", column: "matching_previous_year_intake_id"
  add_foreign_key "intakes", "vita_partners"
  add_foreign_key "notes", "clients"
  add_foreign_key "notes", "users"
  add_foreign_key "organization_lead_roles", "vita_partners"
  add_foreign_key "outgoing_emails", "clients"
  add_foreign_key "outgoing_emails", "users"
  add_foreign_key "outgoing_text_messages", "clients"
  add_foreign_key "outgoing_text_messages", "users"
  add_foreign_key "recaptcha_scores", "clients"
  add_foreign_key "signup_selections", "users"
  add_foreign_key "site_coordinator_roles_vita_partners", "site_coordinator_roles"
  add_foreign_key "site_coordinator_roles_vita_partners", "vita_partners"
  add_foreign_key "source_parameters", "vita_partners"
  add_foreign_key "state_file_archived_intake_access_logs", "state_file_archived_intake_requests"
  add_foreign_key "state_file_archived_intake_access_logs", "state_file_archived_intakes", validate: false
  add_foreign_key "state_routing_fractions", "state_routing_targets"
  add_foreign_key "state_routing_fractions", "vita_partners"
  add_foreign_key "system_notes", "clients"
  add_foreign_key "system_notes", "users"
  add_foreign_key "tax_return_assignments", "tax_returns"
  add_foreign_key "tax_return_assignments", "users", column: "assigner_id"
  add_foreign_key "tax_return_selection_tax_returns", "tax_return_selections"
  add_foreign_key "tax_return_selection_tax_returns", "tax_returns"
  add_foreign_key "tax_return_transitions", "tax_returns"
  add_foreign_key "tax_returns", "clients"
  add_foreign_key "tax_returns", "users", column: "assigned_user_id"
  add_foreign_key "team_member_roles_vita_partners", "team_member_roles"
  add_foreign_key "team_member_roles_vita_partners", "vita_partners"
  add_foreign_key "user_notifications", "users"
  add_foreign_key "users", "users", column: "invited_by_id"
  add_foreign_key "verification_attempt_transitions", "verification_attempts"
  add_foreign_key "vita_partner_zip_codes", "vita_partners"
  add_foreign_key "vita_partners", "coalitions"
  add_foreign_key "vita_providers", "provider_scrapes", column: "last_scrape_id"
  add_foreign_key "w2_box14s", "w2s"
  add_foreign_key "w2_state_fields_groups", "w2s"
end
