require "rails_helper"
require "rspec/rails"
require_relative "../../helpers/authentication_helpers.rb"
require_relative "../../helpers/selenium_options.rb"

RSpec.describe "List Groups", type: :feature do
  include AuthenticationHelpers

  it "lists groups associated with users" do
    log_in(ENV["CSSP_ADMIN_EMAIL"], ENV["CSSP_ADMIN_PASSWORD"])

    click_link "Group Management"
    expect(page).to have_content "Admin"
  end
  after do
    log_out
  end
end
