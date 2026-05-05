class ApplicationController < ActionController::Base
  include Clerk::Authenticatable
  include Authenticated

  allow_browser versions: :modern

  private

  def command_bus
    Rails.configuration.command_bus
  end
end
