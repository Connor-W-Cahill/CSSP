require "rails_helper"
require "rspec/rails"
require_relative "../../helpers/authentication_helpers.rb"
require_relative "../../helpers/selenium_options.rb"

RSpec.describe "List Users", type: :feature do
  include AuthenticationHelpers

  it "Lists all user emails" do
    log_in(ENV["CSSP_ADMIN_EMAIL"], ENV["CSSP_ADMIN_PASSWORD"])

    click_link "Manage Accounts"
    expect(page).to have_content ENV["CSSP_ADMIN_EMAIL"]
  end
  after do
    log_out
  end
end
