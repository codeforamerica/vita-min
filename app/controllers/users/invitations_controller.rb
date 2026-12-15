class Users::InvitationsController < Devise::InvitationsController
  include AccessControllable
  include RoleHelper

  # Devise::InvitationsController from devise-invitable uses some before_actions to validate
  # data being passed in. This skips those and uses before_action methods to customize
  # access control and error messages.
  skip_before_action :authenticate_inviter!
  skip_before_action :has_invitations_left?
  skip_before_action :resource_from_invitation_token

  before_action :require_sign_in, only: [:new]
  before_action only: [:create] do
    # If an anonymous user tries to send an invitation, send them to the invitation page after sign-in.
    require_sign_in(redirect_after_login: new_user_invitation_path)
  end
  before_action :load_and_authorize_groups, only: [:new, :create]
  before_action :load_role, only: [:create]
  # On load, role arrives as a query param. On POST,
  # it's nested under params[:user][:role]. The view only reads the top-level one,
  # so mirror it here for every path through #create, including the
  # standard devise_invitable re-render of :new when validation fails.
  before_action -> { params[:role] = params.dig(:user, :role) }, only: [:create]

  authorize_resource :user, only: [:new, :create]
  before_action :require_valid_invitation_token, only: [:edit, :update]

  def create
    if user_already_exists?
      flash[:alert] = "Cannot invite #{invite_params[:email]} - user already exists."
      redirect_to invitations_path and return
    end

    unless @role.valid?
      # Org leads can invite org leads, site coordinators, and team members.
      # For those role types, when the inviter is an org lead, show field-level errors on the
      # form instead of a redirect, so required-field messaging can display
      # under each field. Other inviters (e.g. Admin) keep existing flow.
      if org_lead_invite_with_custom_field_errors?
        self.resource = resource_class.new(invite_params)
        resource.valid?
        render :new and return
      end

      flash[:alert] = "Unable to send invitation. Must select vita partner."
      redirect_to invitations_path and return
    end

    # Authorization depends on the role's attributes (e.g. organization/sites), so it can only
    # run once we know the role is valid. Otherwise, a blank required field (which we want to
    # show as a field-level validation error) would fail the Ability check first and
    # raise a 403.
    authorize!(:create, @role)

    super
  end

  def update
    if User.google_login_domain?(resource.email)
      raw_invitation_token = update_resource_params[:invitation_token]
      self.resource = accept_resource
      invitation_accepted = resource.errors.empty?

      if invitation_accepted
        flash[:notice] = [
          I18n.t('devise.invitations.updated'),
          I18n.t("controllers.users.sessions_controller.must_use_admin_sign_in")
        ].join("\n")
        redirect_to new_user_session_path
      else
        resource.invitation_token = raw_invitation_token
        render :edit
      end
    else
      super
    end
  end

  private

  def user_already_exists?
    User.find_by(email: invite_params[:email]).present?
  end

  def org_lead_invite_with_custom_field_errors?
    current_user.org_lead? &&
      [OrganizationLeadRole::TYPE, SiteCoordinatorRole::TYPE, TeamMemberRole::TYPE].include?(params[:role])
  end
  helper_method :org_lead_invite_with_custom_field_errors?

  def load_and_authorize_groups
    @vita_partners = current_user.accessible_vita_partners
    @coalitions = current_user.accessible_coalitions
  end

  def load_role
    @role = role_from_params(params.dig(:user, :role), params)
    authorize!(:create, @role.class)
  end

  # Override superclass method for default params for newly created invites, allowing us to add attributes
  def invite_params
    params.require(:user).permit(:name, :email).merge(role: @role)
  end

  # Override superclass method for accepted invite params, allowing us to add attributes
  def update_resource_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :invitation_token, :timezone).merge(high_quality_password_as_of: DateTime.now)
  end

  # Path after successfully sending an invite
  def after_invite_path_for(_user)
    invitations_path
  end

  # Path after accepting an invite and setting a password
  def after_accept_path_for(_user)
    hub_user_profile_path
  end

  # replaces #resource_from_invitation_token so we can render a not_found template if the token is bad
  def require_valid_invitation_token
    unless raw_invitation_token.present? && get_user_by_invitation_token
      render :not_found, status: :not_found
    end
  end

  def raw_invitation_token
    # on GET invitation_token is a top-level query param
    return params[:invitation_token] if action_name == "edit"

    update_resource_params[:invitation_token]
  end

  def get_user_by_invitation_token
    self.resource = resource_class.find_by_invitation_token(raw_invitation_token, true)
  end
end
