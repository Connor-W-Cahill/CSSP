require "rails_helper"
require "rspec/rails"
require_relative "../../helpers/authentication_helpers.rb"
require_relative "../../helpers/selenium_options.rb"

RSpec.describe "Create secret", type: :feature, js: true do
  include AuthenticationHelpers

  it "creates a secret" do
    log_in(ENV["CSSP_ADMIN_EMAIL"], ENV["CSSP_ADMIN_PASSWORD"])

    click_link "Manage Secrets"

    #Create the secret
    click_button "New Secret"
    fill_in "Enter Secret Name...", with: "Test Secret"
    fill_in "Enter Secret Data...", with: "Test Data"
    fill_in "Enter Secret Description...", with: "Test Description"

    click_button "Create Secret"

    expect(page).to have_content("Test Secret")
  end

  after do
    log_out
  end
end
