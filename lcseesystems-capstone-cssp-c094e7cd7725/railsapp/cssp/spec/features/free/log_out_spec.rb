require "rails_helper"
require "rspec/rails"
require_relative "../../helpers/authentication_helpers.rb"
require_relative "../../helpers/selenium_options.rb"

RSpec.describe "Log out", type: :feature, js: true do
  include AuthenticationHelpers

  it "allows a user to log out" do
    log_in(ENV["CSSP_ADMIN_EMAIL"], ENV["CSSP_ADMIN_PASSWORD"])
    log_out
    expect(page).to have_current_path("/users/sign_in")
  end
end
