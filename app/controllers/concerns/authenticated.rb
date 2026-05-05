module Authenticated
  extend ActiveSupport::Concern

  included do
    helper_method :current_user_id
    helper_method :user_signed_in?
  end

  def current_user_id
    # In a real app, we'd use the Clerk middleware to populate this.
    # For this exercise, we'll read it from the Clerk session.
    request.env['clerk.session_claims']&.dig('sub')
  end

  def user_signed_in?
    current_user_id.present?
  end

  def authenticate_user!
    unless user_signed_in?
      redirect_to root_path, alert: "You must be signed in to perform this action."
    end
  end
end
