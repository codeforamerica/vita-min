if Rails.env.production?
  # Avoid installing testing/time_helpers in production
  class Seeder; end
  return
end

require 'active_support/testing/time_helpers'

class Seeder
  include ActiveSupport::Testing::TimeHelpers

  def self.load_fraud_indicators
    return unless File.exist?('config/fraud_indicators.key')

    JSON.parse(Rails.application.encrypted('app/models/fraud/indicators.json.enc', key_path: 'config/fraud_indicators.key', env_key: 'FRAUD_INDICATORS_KEY').read).each do |indicator_attributes|
      indicator = Fraud::Indicator.find_or_initialize_by(name: indicator_attributes['name'])

      indicator.assign_attributes(
        indicator_attributes.merge(
          'activated_at' => Time.zone.now,
          'query_model_name' => indicator_attributes['query_model_name']&.constantize
        )
      )
      indicator.save!
    end
  end

  def faqify!
    faq_json = JSON.parse(File.read('./db/seeds/faq.json'))
    faq_json.each do |cat_slug, data|
      new_cat = FaqCategory.find_or_create_by(slug: cat_slug)
      new_cat.update!(data.without("items"))
      data["items"].each do |item_data|
        fi = FaqItem.find_or_initialize_by(faq_category_id: new_cat.id, slug: item_data["slug"])
        fi.update(item_data)
        fi.save!
      end
      new_cat.save!
    end
  end

  def run
    self.class.load_fraud_indicators

    # create some realistic faqs
    faqify!

    Flipper.enable(:eitc)

    VitaProvider.find_or_initialize_by(name: "Public Library of the Seed Data").update(irs_id: "12345", coordinates: Geometry.coords_to_point(lat: 37.781707, lon: -122.408363), details: "972 Mission St\nSan Francisco, CA 94103\nAsk for help at the front desk\nFull Service\n415-555-1212")
    national_org = VitaPartner.find_or_create_by!(name: "GYR National Organization", type: Organization::TYPE)
    national_org.update(allows_greeters: true, national_overflow_location: true)

    ctc_org = VitaPartner.find_or_create_by!(name: "GetCTC.org", type: Organization::TYPE)
    VitaPartner.find_or_create_by!(name: "GetCTC.org (Site)", type: Site::TYPE, parent_organization: ctc_org)

    DefaultErrorMessages.generate!(service_type: :ctc)
    DefaultErrorMessages.generate!(service_type: :state_file)

    koalas = Coalition.find_or_create_by(name: "Koala Koalition")
    Coalition.find_or_create_by(name: "Cola Coalition")

    vp1 = first_org = VitaPartner.find_or_create_by!(
      name: "Oregano Org",
      allows_greeters: true,
      type: Organization::TYPE
    )
    SourceParameter.find_or_create_by(code: "oregano", vita_partner_id: vp1.id)
    StateRoutingTarget.find_or_create_by(target: vp1, state_abbreviation: "TX")

    vp2 = VitaPartner.find_or_create_by!(
      name: "Orangutan Organization",
      coalition: koalas,
      type: Organization::TYPE
    )

    SourceParameter.find_or_create_by!(code: "orangutan", vita_partner_id: vp2.id)

    first_site = VitaPartner.find_or_create_by!(
      name: "Liberry Site",
      parent_organization: first_org,
      type: Site::TYPE,
      processes_ctc: true
    )

    SourceParameter.find_or_create_by!(code: "libeery", vita_partner_id: first_site.id)

    VitaPartnerZipCode.find_or_create_by!(
      zip_code: "94117",
      vita_partner: first_org,
    )

    VitaPartnerZipCode.find_or_create_by!(
      zip_code: "94016",
      vita_partner: first_site,
    )

    #Routing cascade test data (prior-year cascade)

    # Zip code routing: Organization
    zip_org = VitaPartner.find_or_create_by!(name: "Test Zip Org", type: Organization::TYPE)
    zip_org.update!(capacity_limit: nil)
    VitaPartnerZipCode.find_or_create_by!(zip_code: "10001", vita_partner: zip_org)

    # Zip code routing: Site (capacity lives on the parent org)
    zip_site_parent = VitaPartner.find_or_create_by!(name: "Test Zip Site Parent Org", type: Organization::TYPE)
    zip_site_parent.update!(capacity_limit: nil)
    zip_site = VitaPartner.find_or_create_by!(name: "Test Zip Site", type: Site::TYPE, parent_organization: zip_site_parent)
    VitaPartnerZipCode.find_or_create_by!(zip_code: "10002", vita_partner: zip_site)

    # State routing: Organization (100% of traffic in NY)
    state_org = VitaPartner.find_or_create_by!(name: "Test State Org", type: Organization::TYPE)
    state_org.update!(capacity_limit: nil)
    state_org_target = StateRoutingTarget.find_or_create_by!(target: state_org, state_abbreviation: "NY")
    StateRoutingFraction.find_or_create_by!(vita_partner: state_org, state_routing_target: state_org_target).update!(routing_fraction: 1.0)

    # State routing: Site (100% of traffic in TX, capacity lives on parent org)
    state_site_parent = VitaPartner.find_or_create_by!(name: "Test State Site Parent Org", type: Organization::TYPE)
    state_site_parent.update!(capacity_limit: nil)
    state_site = VitaPartner.find_or_create_by!(name: "Test State Site", type: Site::TYPE, parent_organization: state_site_parent)
    state_site_target = StateRoutingTarget.find_or_create_by!(target: state_site_parent, state_abbreviation: "TX")
    StateRoutingFraction.find_or_create_by!(vita_partner: state_site, state_routing_target: state_site_target).update!(routing_fraction: 1.0)

    strong_shared_password = "vitavitavitavita"

    # organization lead user
    user = User.where(email: "skywalker@example.com").first_or_initialize
    user.assign_attributes(name: "Luke Skywalker", password: strong_shared_password)
    user.role = OrganizationLeadRole.create(organization: first_org) if user.new_record? || user.role_type != OrganizationLeadRole::TYPE
    user.save(validate: false)

    # site coordinator user
    user = User.where(email: "cucumber@example.com").first_or_initialize
    user.assign_attributes(name: "Cindy Cucumber", password: strong_shared_password)
    user.role = SiteCoordinatorRole.create(sites: [first_site]) if user.new_record? || user.role_type != SiteCoordinatorRole::TYPE
    user.save(validate: false)

    # site team member user
    user = User.where(email: "melon@example.com").first_or_initialize
    user.assign_attributes(name: "Marty Melon", password: strong_shared_password)
    user.role = TeamMemberRole.create(sites: [first_site]) if user.new_record? || user.role_type != TeamMemberRole::TYPE
    user.save(validate: false)

    # coalition lead user
    user = User.where(email: "lemon@example.com").first_or_initialize
    user.assign_attributes(name: "Lola Lemon", password: strong_shared_password)
    user.role = CoalitionLeadRole.create(coalition: koalas) if user.new_record? || user.role_type != CoalitionLeadRole::TYPE
    user.save(validate: false)

    # additional user
    additional_user = User.where(email: "princess@example.com").first_or_initialize
    additional_user.assign_attributes(name: "Lea Amidala Organa", password: strong_shared_password)
    additional_user.role = OrganizationLeadRole.create(organization: first_org) if additional_user.new_record? || additional_user.role_type != OrganizationLeadRole::TYPE
    additional_user.save(validate: false)

    # nj user
    nj_user = User.where(email: "stew@example.com").first_or_initialize
    nj_user.assign_attributes(name: "Stewart Stringbean", password: strong_shared_password)
    nj_user.role = StateFileNjStaffRole.create if nj_user.new_record? || nj_user.role_type != StateFileNjStaffRole::TYPE
    nj_user.save(validate: false)

    if Rails.configuration.google_login_enabled
      pairs_file_data = YAML.safe_load(File.read(Rails.root.join(".pairs")))
      admin_names = pairs_file_data["pairs"]
      admin_emails = pairs_file_data["email_addresses"]
      admin_emails.each do |initials, email_address|
        admin_user = User.where(email: email_address).first_or_initialize
        admin_user.assign_attributes(name: admin_names[initials], password: Devise.friendly_token[0, 20])
        admin_user.role = AdminRole.create(engineer: true, state_file: true) if admin_user.new_record? || admin_user.role_type != AdminRole::TYPE
        admin_user.save(validate: false)
      end
    end

    admin_user = User.where(email: "admin@example.com").first_or_initialize
    admin_user.assign_attributes(name: "Admin Amdapynurian", password: "theforcevita")
    admin_user.role = AdminRole.create(state_file: true) if admin_user.new_record? || admin_user.role_type != AdminRole::TYPE
    admin_user.save(validate: false)

    greeter_user = User.where(email: "greeter@example.com").first_or_initialize
    greeter_user.assign_attributes(name: "Greeter Greg (GYR Greeter)", password: strong_shared_password)
    greeter_user.role = GreeterRole.create if greeter_user.new_record? || greeter_user.role_type != GreeterRole::TYPE
    greeter_user.save(validate: false)

    intake = find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Captain",
      primary_last_name: "Hook",
      sms_phone_number: "+14155551212",
      email_address: "crunch@example.com",
      primary_last_four_ssn: "3333",
      primary_consented_to_service: "yes",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      bank_name: "Self-help United",
      bank_routing_number: "011234567",
      bank_account_number: "87654321",
      bank_account_type: "checking",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2019, assigned_user: user, current_state: "intake_ready" },
        { year: 2018, current_state: "intake_ready" }
      ]
    )
    client = intake.client

    document1 = Document.find_or_initialize_by(display_name: "My Employment", document_type: "Employment", client: client, intake: intake)
    attach_upload_to_document(document1)
    document2 = Document.find_or_initialize_by(display_name: "Identity Document", document_type: "ID", client: client, intake: intake)
    attach_upload_to_document(document2, pass_screener: false)
    document3 = Document.find_or_initialize_by(display_name: "An old document type", document_type: "F13614C / F15080 2020", client: client, intake: intake)
    attach_upload_to_document(document3, pass_screener: false)

    unless client.outgoing_text_messages.present?
      OutgoingTextMessage.create!(client: client, body: "Hey client, nice to meet you", user: user, sent_at: 3.days.ago, to_phone_number: "+14155551212")
      OutgoingTextMessage.create!(client: client, body: "Hope you're having a good day", user: user, sent_at: 2.days.ago, to_phone_number: "+14155551212")
      OutgoingTextMessage.create!(client: client, body: "Thanks and have a good night!", user: user, sent_at: 1.day.ago, to_phone_number: "+14155551212")
    end

    unless client.incoming_text_messages.present?
      IncomingTextMessage.create!(client: client, body: "I am sending you some info.", received_at: 1.day.ago, from_phone_number: intake.sms_phone_number)
      IncomingTextMessage.create!(client: client, body: "What's up with my taxes?", received_at: DateTime.now, from_phone_number: "+14155551212")
    end

    unless client.notes.present?
      Note.create!(client: client, user: additional_user, body: "This is an incoming note!")
      Note.create!(client: client, user: user, body: "This is an outgoing note :)", created_at: 2.days.ago)
    end

    find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Peter",
      primary_last_name: "Pan",
      sms_phone_number: "+14155551999",
      email_address: "peter@example.com",
      primary_last_four_ssn: "2222",
      primary_consented_to_service: "yes",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      bank_name: "Banky bank",
      bank_routing_number: "011234569",
      bank_account_number: "87654323",
      bank_account_type: "checking",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2022, assigned_user: user, current_state: "intake_ready" },
        { year: 2023, current_state: "intake_ready" }
      ]
    )

    # Use this client for portal login; log in by email address & run rails jobs:work for the verification code; see SSN last 4 below
    _married_intake = find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Lucky",
      primary_last_name: "Charms",
      sms_phone_number: "+14155551212",
      primary_last_four_ssn: "1111",
      email_address: "charms@example.com",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      filing_joint: "yes",
      spouse_first_name: "Marsha",
      spouse_last_name: "Charms",
      spouse_email_address: "justthemarshmallows@example.com",
      primary_consented_to_service: "yes",
      primary_consented_to_service_ip: "127.0.0.1",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2020, current_state: :prep_preparing }
      ]
    )

    # couple more intakes to test log-in / lock out in GYR with
    find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Tinker",
      primary_last_name: "Bell",
      sms_phone_number: "+14155557789",
      email_address: "tink@example.com",
      primary_last_four_ssn: "4444",
      primary_consented_to_service: "yes",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      bank_name: "Self-help United",
      bank_routing_number: "011234568",
      bank_account_number: "87654324",
      bank_account_type: "checking",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2024, assigned_user: user, current_state: "intake_ready" },
      ]
    )
    find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Wendy",
      primary_last_name: "Darling",
      sms_phone_number: "+14152223311",
      email_address: "wdarling@example.com",
      primary_last_four_ssn: "5555",
      primary_consented_to_service: "yes",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      bank_name: "Self-help United",
      bank_routing_number: "011234512",
      bank_account_number: "87654300",
      bank_account_type: "checking",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2024, assigned_user: user, current_state: "intake_ready" },
      ]
    )

    ## TAMMY TOMATO
    ## a single-year client auto-advanced to Ready for review
    intake = find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Tammy Tomato",
      primary_last_name: "Tomato",
      state_of_residence: "American Samoa",
      sms_phone_number: "+14155551212",
      email_address: "tammy_tomato@example.test",
      primary_last_four_ssn: "3333",
      primary_consented_to_service: "yes",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      bank_name: "Breadloaf Credit Union",
      bank_routing_number: "011234567",
      bank_account_number: "87654321",
      bank_account_type: "checking",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2025, assigned_user: user, current_state: "intake_ready",
          auto_advanced: true }
      ]
    )
    client = intake.client
    tammy_photo_id = Document.find_or_initialize_by(
      display_name: "Tammy's driver's license",
      document_type: DocumentTypes::Identity.key,
      client: client,
      intake: intake)
    attach_upload_to_document(tammy_photo_id, fixture_filename: 'picture_id.jpg')
    tammy_ssn = Document.find_or_initialize_by(
      display_name: "Tammy's SSN card",
      document_type: DocumentTypes::SsnItin.key,
      client: client,
      intake: intake)
    attach_upload_to_document(tammy_ssn, fixture_filename: 'social-security-card-example.gif')

    ## COURTNEY CAULIFLOWER
    ## a client with one Needs review document and one missing document
    intake = find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Courtney Cauliflower",
      primary_last_name: "Cauliflower",
      state_of_residence: "Puerto Rico",
      sms_phone_number: "+14155551212",
      email_address: "courtney_cauliflower@example.test",
      primary_last_four_ssn: "3333",
      primary_consented_to_service: "yes",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      bank_name: "Breadloaf Credit Union",
      bank_routing_number: "011234567",
      bank_account_number: "87654321",
      bank_account_type: "checking",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2025, assigned_user: user, current_state: "intake_needs_doc_help" } ]
    )
    client = intake.client
    courtney_doc_needs_review = Document.find_or_initialize_by(
      display_name: "Courney's ID",
      document_type: DocumentTypes::Identity.key,
      client: client,
      intake: intake)
    attach_upload_to_document(courtney_doc_needs_review, pass_screener: false, fixture_filename: 'irs-w-7-blank.pdf',
      assessment_explanation: 'This appears to be a W-7 form as opposed to a photo ID.')
    intake.update!(had_gambling_income: 'yes') # Recommend W-2G
    intake.update!(had_retirement_income: 'yes') # Require 1099-R
    # Regarding Missing doc: assumption is that work done
    # under GYR1-1370 will cause a Missing Document placeholder
    # row to appear in the Documents tab for 1099-R

    ## ISABELLA RUTABAGA
    ## a multi-year client
    intake = find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "Isabella Rutabaga",
      primary_last_name: "Rutabaga",
      sms_phone_number: "+14155551212",
      email_address: "isabella_rutabaga@example.test",
      state_of_residence: "Guam",
      primary_last_four_ssn: "3333",
      primary_consented_to_service: "yes",
      sms_notification_opt_in: :yes,
      email_notification_opt_in: :yes,
      bank_name: "Self-help United",
      bank_routing_number: "011234567",
      bank_account_number: "87654321",
      bank_account_type: "checking",
      client_attributes: {
        vita_partner: first_org
      },
      tax_return_attributes: [
        { year: 2024, assigned_user: user, current_state: "intake_ready" },
        { year: 2025, assigned_user: user, current_state: "intake_ready" }
      ]
    )
    client = intake.client
    isa_2024_doc = Document.find_or_initialize_by(
      display_name: "Grant money (1099-G)",
      document_type: DocumentTypes::Form1099G.key,
      client: client,
      intake: intake,
      tax_return: client.tax_returns.order(:year)[0]
    )
    attach_upload_to_document(isa_2024_doc, fixture_filename: 'irs-form-1099-g-blank.pdf')
    isa_2025_doc = Document.find_or_initialize_by(
      display_name: "Grad school tuition (1098-T)",
      document_type: DocumentTypes::Form1098T.key,
      client: client,
      intake: intake,
      tax_return: client.tax_returns.order(:year)[1])
    attach_upload_to_document(isa_2025_doc, fixture_filename: 'irs-form-1098-t-blank.pdf')

    recently_contacted_intake = find_or_create_intake_and_client(
      Intake::GyrIntake,
      primary_first_name: "RecentlyContacted",
      primary_last_name: "Smith",
      sms_phone_number: "+14155551213",
      tax_return_attributes: [
        { year: 2021 }
      ]
    )
    OutgoingTextMessage.find_or_initialize_by(client: recently_contacted_intake.client).update!(
      to_phone_number: recently_contacted_intake.sms_phone_number,
      sent_at: DateTime.now,
      body: "Hello there!"
    )

    travel_to SLABusinessDays.before(4) do
      approaching_sla_intake = find_or_create_intake_and_client(
        Intake::GyrIntake,
        primary_first_name: "NotSoRecentlyContacted",
        primary_last_name: "Smith",
        sms_phone_number: "+14155551214",
        tax_return_attributes: [
          { year: 2021 }
        ]
      )
      OutgoingTextMessage.find_or_initialize_by(client: approaching_sla_intake.client).update!(
        to_phone_number: recently_contacted_intake.sms_phone_number,
        sent_at: DateTime.now,
        body: "Hello there!"
      )
    end

    travel_to SLABusinessDays.before(10) do
      breached_sla_intake = find_or_create_intake_and_client(
        Intake::GyrIntake,
        primary_first_name: "LongAgoContacted",
        primary_last_name: "Smith",
        sms_phone_number: "+14155551214",
        tax_return_attributes: [
          { year: 2021 }
        ]
      )
      OutgoingTextMessage.find_or_initialize_by(client: breached_sla_intake.client).update!(
        to_phone_number: recently_contacted_intake.sms_phone_number,
        sent_at: DateTime.now,
        body: "Hello there!"
      )
    end

    intake_for_verification_attempt_1 = find_or_create_intake_and_client(
      Intake::CtcIntake,
      primary_first_name: "VerifierOne",
      primary_last_name: "Smith",
      primary_consented_to_service: "yes",
      product_year: 2022,
      tax_return_attributes: [{ year: 2021, current_state: "intake_ready", filing_status: "single" }],
    )

    va1_client = intake_for_verification_attempt_1.client
    efile_submission = va1_client.efile_submissions.last || va1_client.tax_returns.last.efile_submissions.create
    Fraud::Score.create_from(efile_submission) unless efile_submission.fraud_score.present?

    attempt = VerificationAttempt.find_or_initialize_by(client: va1_client) do |attempt|
      add_images_to_verification_attempt(attempt)
      attempt.save
    end
    attempt.transition_to(:pending)

    intake_for_verification_attempt_2 = find_or_create_intake_and_client(
      Intake::CtcIntake,
      primary_first_name: "VerifierTwo",
      primary_last_name: "Smith",
      primary_consented_to_service: "yes",
      product_year: 2022,
      tax_return_attributes: [{ year: 2021, current_state: "intake_ready", filing_status: "single" }],
    )
    va2_client = intake_for_verification_attempt_2.client
    efile_submission = va2_client.efile_submissions.last || va2_client.tax_returns.last.efile_submissions.create
    Fraud::Score.create_from(efile_submission) unless efile_submission.fraud_score.present?

    bypass_attempt = VerificationAttempt.find_or_initialize_by(client: va2_client) do |attempt|
      add_images_to_verification_attempt(attempt)
      attempt.save
    end
    bypass_attempt.transition_to(:pending)


    verifying_with_restricted_intake = find_or_create_intake_and_client(
        Intake::CtcIntake,
        primary_first_name: "RestrictedVerifier",
        primary_last_name: "Smith",
        primary_consented_to_service: "yes",
        product_year: 2022,
        tax_return_attributes: [{ year: 2021, current_state: "intake_ready", filing_status: "single" }],
    )

    verifying_with_restricted_intake.client.touch(:restricted_at)
    restricted_attempt = VerificationAttempt.find_or_initialize_by(client: verifying_with_restricted_intake.client) do |attempt|
      attempt.client_bypass_request = "I don't have an ID but I'd like to submit my taxes."
      add_images_to_verification_attempt(attempt)
      attempt.save
    end
    restricted_attempt.transition_to(:pending)

    eitc_under_twenty_four_qc = find_or_create_intake_and_client(
      Intake::CtcIntake,
      primary_first_name: "EitcUnderTwentyFourQC",
      primary_last_name: "Smith",
      primary_consented_to_service: "yes",
      primary_birth_date: 20.years.ago,
      claim_eitc: 'yes',
      exceeded_investment_income_limit: 'no',
      primary_tin_type: 'ssn',
      email_address: "yfong+EitcUnderTwentyFourQC@codeforamerica.org",
      email_address_verified_at: Time.current,
      product_year: 2022,
      tax_return_attributes: [{ year: 2021, current_state: "file_hold", filing_status: "single" }],
      dependent_attributes: [
        {
          first_name: "QC",
          last_name: "Smith",
          relationship: "niece",
          birth_date: 5.years.ago,
          full_time_student: "no",
          permanently_totally_disabled: "no",
          provided_over_half_own_support: "no",
          filed_joint_return: "no",
          months_in_home: 7,
          cant_be_claimed_by_other: "yes",
          claim_anyway: "yes",
          tin_type: "ssn",
          ssn: "123121234"
        }
      ],
      w2_attributes: [
        {
          employee: 'primary',
          employee_street_address: "456 Somewhere Ave",
          employee_city: "Cleveland",
          employee_state: "OH",
          employee_zip_code: "44092",
          employer_ein: "123456789",
          employer_name: "Code for America",
          employer_street_address: "123 Main St",
          employer_city: "San Francisco",
          employer_state: "CA",
          employer_zip_code: "94414",
          wages_amount: 100.10,
          federal_income_tax_withheld: 20.34,
        }
      ],
    )

    create_efile_security_info(eitc_under_twenty_four_qc.client) if eitc_under_twenty_four_qc.client.efile_security_informations.none?

    if eitc_under_twenty_four_qc.client.efile_submissions.none?
      eitc_under_twenty_four_qc_efile_submission = eitc_under_twenty_four_qc.client.tax_returns.last.efile_submissions.create
      # Faking these out because we removed CTC code from the state machine - hopefully it's sufficiently realistic
      EfileSubmissionTransition.create(efile_submission: eitc_under_twenty_four_qc_efile_submission, to_state: :preparing, sort_key: 1, most_recent: false)
      EfileSubmissionTransition.create(efile_submission: eitc_under_twenty_four_qc_efile_submission, to_state: :queued, sort_key: 2, most_recent: false)
      EfileSubmissionTransition.create(efile_submission: eitc_under_twenty_four_qc_efile_submission, to_state: :transmitted, sort_key: 3, most_recent: false)
      EfileSubmissionTransition.create(efile_submission: eitc_under_twenty_four_qc_efile_submission, to_state: :rejected, sort_key: 4, most_recent: true)
      efile_error = EfileError.create!(expose: true)
      eitc_under_twenty_four_qc_efile_submission.last_client_accessible_transition.efile_submission_transition_errors.create(efile_error: efile_error)
    end

    eitc_mfj_qc = find_or_create_intake_and_client(
      Intake::CtcIntake,
      primary_first_name: "EitcMFJQC",
      primary_last_name: "Smith",
      primary_consented_to_service: "yes",
      primary_birth_date: 35.years.ago,
      spouse_first_name: "Spouse",
      spouse_last_name: "Smith",
      spouse_birth_date: 35.years.ago,
      claim_eitc: 'yes',
      exceeded_investment_income_limit: 'no',
      primary_tin_type: 'ssn',
      email_address: "yfong+EitcMFJQC@codeforamerica.org",
      email_address_verified_at: Time.current,
      product_year: 2022,
      tax_return_attributes: [{ year: 2021, current_state: "file_hold", filing_status: "married_filing_jointly" }],
      dependent_attributes: [
        {
          first_name: "QC",
          last_name: "Smith",
          relationship: "niece",
          birth_date: 5.years.ago,
          full_time_student: "no",
          permanently_totally_disabled: "no",
          provided_over_half_own_support: "no",
          filed_joint_return: "no",
          months_in_home: 7,
          cant_be_claimed_by_other: "yes",
          claim_anyway: "yes",
          tin_type: "ssn",
          ssn: "123121234"
        }
      ],
      w2_attributes: [
        {
          employee: 'primary',
          employee_street_address: "456 Somewhere Ave",
          employee_city: "Cleveland",
          employee_state: "OH",
          employee_zip_code: "44092",
          employer_ein: "123456789",
          employer_name: "Code for America",
          employer_street_address: "123 Main St",
          employer_city: "San Francisco",
          employer_state: "CA",
          employer_zip_code: "94414",
          wages_amount: 100.10,
          federal_income_tax_withheld: 20.34,
        }
      ],
    )

    if eitc_mfj_qc.client.efile_submissions.none?
      eitc_mfj_qc_efile_submission = eitc_mfj_qc.client.tax_returns.last.efile_submissions.create
      # Faking these out because we removed CTC code from the state machine - hopefully it's sufficiently realistic
      EfileSubmissionTransition.create(efile_submission: eitc_mfj_qc_efile_submission, to_state: :preparing, sort_key: 1, most_recent: false)
      EfileSubmissionTransition.create(efile_submission: eitc_mfj_qc_efile_submission, to_state: :queued, sort_key: 2, most_recent: false)
      EfileSubmissionTransition.create(efile_submission: eitc_mfj_qc_efile_submission, to_state: :transmitted, sort_key: 3, most_recent: false)
      EfileSubmissionTransition.create(efile_submission: eitc_mfj_qc_efile_submission, to_state: :rejected, sort_key: 4, most_recent: true)
      efile_error = EfileError.create!(expose: true, auto_cancel: false, code: 'not-auto-cancel', message: 'this is an error that is not auto cancel')
      auto_cancel_efile_error = EfileError.create!(expose: true, auto_cancel: true, code: 'auto-cancel', message: 'this is an error that is auto cancel')
      eitc_mfj_qc_efile_submission.last_client_accessible_transition.efile_submission_transition_errors.create(efile_error: efile_error)
      eitc_mfj_qc_efile_submission.last_client_accessible_transition.efile_submission_transition_errors.create(efile_error: auto_cancel_efile_error)
    end

    find_or_create_intake_and_client(
      Intake::CtcIntake,
      product_year: 2022,
      primary_first_name: "EitcNoQC",
      primary_last_name: "Smith",
      primary_consented_to_service: "yes",
      primary_birth_date: 35.years.ago,
      claim_eitc: 'yes',
      exceeded_investment_income_limit: 'no',
      primary_tin_type: 'ssn',
      email_address: "yfong+EitcNoQC@codeforamerica.org",
      email_address_verified_at: Time.current,
      current_step: "/en/questions/w2s",
      tax_return_attributes: [{ year: 2021, current_state: "intake_in_progress", filing_status: "single" }],
      w2_attributes: [
        {
          employee: 'primary',
          employee_street_address: "456 Somewhere Ave",
          employee_city: "Cleveland",
          employee_state: "OH",
          employee_zip_code: "44092",
          employer_ein: "123456789",
          employer_name: "Code for America",
          employer_street_address: "123 Main St",
          employer_city: "San Francisco",
          employer_state: "CA",
          employer_zip_code: "94414",
          wages_amount: 100.10,
          federal_income_tax_withheld: 20.34,
        }
      ],
    )

    find_or_create_intake_and_client(
      Archived::Intake::GyrIntake2021,
      primary_first_name: "ArchivedGyr2021",
      primary_last_name: "Adams",
      primary_consented_to_service: "yes",
      primary_birth_date: 75.years.ago,
      primary_tin_type: 'ssn',
      email_address: "archived2021@example.com",
      email_address_verified_at: Time.current,
      tax_return_attributes: [{ year: 2021, current_state: "intake_in_progress", filing_status: "single" }],
    )

    find_or_create_intake_and_client(
      Intake::GyrIntake,
      product_year: 2022,
      primary_first_name: "GyrPy2022",
      primary_last_name: "Bingocard",
      primary_consented_to_service: "yes",
      primary_birth_date: 75.years.ago,
      primary_tin_type: 'ssn',
      email_address: "archived2022@example.com",
      email_address_verified_at: Time.current,
      tax_return_attributes: [{ year: 2021, current_state: "intake_in_progress", filing_status: "single" }],
    )

    Fraud::Indicators::Timezone.create(name: "America/Chicago", activated_at: DateTime.now)
    Fraud::Indicators::Timezone.create(name: "America/Indiana/Indianapolis", activated_at: DateTime.now)
    Fraud::Indicators::Timezone.create(name: "America/Indianapolis", activated_at: DateTime.now)
    Fraud::Indicators::Timezone.create(name: "Mexico/Tijuana", activated_at: nil)
    Fraud::Indicators::Timezone.create(name: "America/New_York", activated_at: DateTime.now)
    Fraud::Indicators::Timezone.create(name: "America/Los_Angeles", activated_at: DateTime.now)
    SearchIndexer.refresh_search_index

    # AZ StateFileArchivedIntakes (5)
    find_or_create_state_file_archived_intake(
      email_address: "archivedaz@example.com",
      hashed_ssn: SsnHashingService.hash("555001234"),
      mailing_apartment: "Apt 2B",
      mailing_city: "Munchkinville",
      mailing_street: "123 Yellow Brick Rd",
      mailing_state: "AZ",
      mailing_zip: "85034",
      state_code: "AZ",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedaz1@example.com",
      hashed_ssn: SsnHashingService.hash("555001235"),
      mailing_apartment: nil,
      mailing_city: "Munchkinville",
      mailing_street: "15 West Tower Blvd",
      mailing_state: "AZ",
      mailing_zip: "85035",
      state_code: "AZ",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedaz2@example.com",
      hashed_ssn: SsnHashingService.hash("555001236"),
      mailing_apartment: "Bldg 5",
      mailing_city: "Munchkinville",
      mailing_street: "15 Maypole St",
      mailing_state: "AZ",
      mailing_zip: "85040",
      state_code: "AZ",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedaz3@example.com",
      hashed_ssn: SsnHashingService.hash("555001237"),
      mailing_apartment: "Bldg A",
      mailing_city: "Thropp City",
      mailing_street: "5 Whispers Ln",
      mailing_state: "AZ",
      mailing_zip: "85001",
      state_code: "AZ",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedaz4@example.com",
      hashed_ssn: SsnHashingService.hash("555001238"),
      mailing_apartment: "APT 2",
      mailing_city: "Winkie County",
      mailing_street: "22-1 Arjiki Centre",
      mailing_state: "AZ",
      mailing_zip: "85701",
      state_code: "AZ",
      tax_year: 2023
    )

    # NY StateFileArchivedIntakes (5)
    find_or_create_state_file_archived_intake(
      email_address: "archivedny@example.com",
      hashed_ssn: SsnHashingService.hash("555009876"),
      mailing_apartment: "Unit 3",
      mailing_city: "Emerald City",
      mailing_street: "555 Tower Ave",
      mailing_state: "NY",
      mailing_zip: "10001",
      state_code: "NY",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedny1@example.com",
      hashed_ssn: SsnHashingService.hash("555009875"),
      mailing_apartment: "Unit 50A",
      mailing_city: "Emerald City",
      mailing_street: "120-12 Underground St",
      mailing_state: "NY",
      mailing_zip: "10006",
      state_code: "NY",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedny2@example.com",
      hashed_ssn: SsnHashingService.hash("555009874"),
      mailing_apartment: "Bldg 5",
      mailing_city: "Shiz",
      mailing_street: "202 University Avenue",
      mailing_state: "NY",
      mailing_zip: "12208",
      state_code: "NY",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedny3@example.com",
      hashed_ssn: SsnHashingService.hash("555009873"),
      mailing_apartment: nil,
      mailing_city: "Wittica",
      mailing_street: "9 Great Railway Rd",
      mailing_state: "NY",
      mailing_zip: "11355",
      state_code: "NY",
      tax_year: 2023
    )

    find_or_create_state_file_archived_intake(
      email_address: "archivedny4@example.com",
      hashed_ssn: SsnHashingService.hash("555009872"),
      mailing_apartment: "Apt 1501",
      mailing_city: "Frottica",
      mailing_street: "12 Purple Meadow Dr",
      mailing_state: "NY",
      mailing_zip: "11101",
      state_code: "NY",
      tax_year: 11101
    )
  end

  def find_or_create_intake_and_client(intake_type, attributes)
    attributes[:preferred_name] = attributes[:primary_first_name] if attributes[:preferred_name].blank?
    attributes[:product_year] = Rails.configuration.product_year if attributes[:product_year].blank? && !intake_type.ancestors.include?(Archived::Intake2021)

    attributes[:visitor_id] = SecureRandom.hex(26)

    finder_columns = [:primary_first_name, :primary_last_name, :preferred_name]
    finder_attributes = attributes.slice(*finder_columns)
    if finder_attributes.blank?
      raise "Seeder must provide at least one of (#{finder_columns.join(', ')}) when making an intake"
    end

    intake = intake_type.find_by(finder_attributes) || intake_type.new(finder_attributes)
    return intake if intake.persisted?

    client_attributes = attributes.delete(:client_attributes)
    unless intake.client
      intake.client = Client.new(client_attributes)
    end

    tax_return_attributes = attributes.delete(:tax_return_attributes)
    dependent_attributes = attributes.delete(:dependent_attributes)
    w2_attributes = attributes.delete(:w2_attributes)
    intake.update!(attributes)

    unless intake.tax_returns.present?
      tax_return_attributes.each do |tax_year_attributes|
        status = tax_year_attributes.delete(:current_state) || "intake_ready"
        auto_advanced = tax_year_attributes.delete(:auto_advanced) || false
        tax_return = intake.client.tax_returns.create(tax_year_attributes)
        tax_return.transition_to!(status, {auto_advanced: auto_advanced})
      end
    end

    unless intake.dependents.present?
      dependent_attributes&.each do |da|
        intake.dependents.create!(da)
      end
    end

    unless intake_type.ancestors.include?(Archived::Intake2021)
      unless intake.w2s_including_incomplete.present?
        w2_attributes&.each do |w2|
          intake.w2s_including_incomplete.create!(w2)
        end
      end
    end

    intake
  end

  def attach_upload_to_document(document, pass_screener: true, fixture_filename: 'document_bundle.pdf',
                                assessment_explanation: nil)
    document.upload.attach(
      io: File.open(Rails.root.join("spec", "fixtures", "files", fixture_filename)),
      filename: fixture_filename
    ) unless document.upload.present?
    document.save

    # DocScreenerJob.perform_later(document.id)
    add_fake_doc_assessment(document, pass: pass_screener,
                            explanation: assessment_explanation) unless document.assessments.present?
  end

  def add_fake_doc_assessment(doc, pass: true, explanation: nil)
    if not explanation
      explanation = "This Form W-2 (Wage and Tax Statement) doc is #{pass ? 'valid' : 'invalid'}."
    end
    matches_doc_type_verdict = pass ? "pass" : "fail"
    suggested_document_type = pass ? doc.document_type : nil
    document_quality_issues = pass ? [] : ["other"]
    result_json = {
      "matches_doc_type_verdict" => matches_doc_type_verdict,
      "suggested_document_type" => suggested_document_type,
      "document_quality_issues" => document_quality_issues,
      "explanation" => explanation,
      "confidence" => 0.95
    }

    DocAssessment.create!(
      document_id: doc.id,
      input_blob_id: doc.upload.blob_id,
      model_id: BedrockDocScreener::MODEL_ID,
      prompt_version: "v2",
      status: "complete",
      raw_response_json: { "id" => "msg_bdrk_idxxxxxx", "role" => "assistant", "type" => "message", "model" => "claude-haiku-4-5-20251001",
                           "usage" => { "input_tokens" => 17728, "output_tokens" => 90, "cache_creation" => { "ephemeral_1h_input_tokens" => 0, "ephemeral_5m_input_tokens" => 0 }, "cache_read_input_tokens" => 0, "cache_creation_input_tokens" => 0 },
                           "content" => [{ "text" => result_json.to_json, "type" => "text" }],
                           "stop_reason" => "end_turn",
                           "stop_sequence" => nil },
      result_json: result_json
    )
  end

  def find_or_create_state_file_archived_intake(attributes)
    finder_columns = [:email_address, :hashed_ssn, :state_code]
    finder_attributes = attributes.slice(*finder_columns)
    if finder_attributes.blank?
      raise "Seeder must provide at least one of (#{finder_columns.join(', ')}) when making an archived intake"
    end

    archived_intake = StateFileArchivedIntake.find_by(finder_attributes) || StateFileArchivedIntake.new(attributes)
    return archived_intake if archived_intake.persisted?

    archived_intake.submission_pdf.attach(
      io: File.open(Rails.root.join("spec", "fixtures", "files", "document_bundle.pdf")),
      filename: "document_bundle.pdf"
    )
    archived_intake.save!
  end

  def add_images_to_verification_attempt(verification_attempt)
    verification_attempt.selfie.attach(
      io: File.open(Rails.root.join("spec", "fixtures", "files", "picture_id.jpg")),
      filename: 'test.jpg',
      content_type: 'image/jpeg'
    ) unless verification_attempt.selfie.present?
    verification_attempt.photo_identification.attach(
      io: File.open(Rails.root.join("spec", "fixtures", "files", "picture_id.jpg")),
      filename: 'test.jpg',
      content_type: 'image/jpeg'
    ) unless verification_attempt.photo_identification.present?
  end

  def create_efile_security_info(client)
    return unless client.efile_security_informations.count < 2

    efile_security_info_params = {
      device_id: "AA" * 20,
      user_agent: "Mozilla/5.0 (iPhone)",
      browser_language: "en-US",
      platform: "iPhone",
      timezone_offset: "+300",
      ip_address: "72.34.67.178",
      recaptcha_score: 0.9e0,
      timezone: "America/New_York",
      client_system_time: DateTime.now
    }
    client.efile_security_informations.create(efile_security_info_params)
  end
end
