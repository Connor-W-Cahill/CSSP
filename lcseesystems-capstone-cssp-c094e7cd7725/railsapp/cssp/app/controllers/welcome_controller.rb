class WelcomeController < ApplicationController

  def index
    variables = %w{GOOGLE_CLIENT_ID GOOGLE_SECRET AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY REGION CSSP_ADMIN_EMAIL TENANT_ID INSTANCE_LENGTH}
    missing = variables.find_all { |v| ENV[v] == nil }
    if missing.empty?
      authenticate_user!
    else
      puts(missing)
      redirect_to action: "bootstrap"
    end
  end
  def bootstrap
    # Do things with the Missing Environment Variables
  end
end
