require "rails_helper"
require "rspec/rails"
require_relative "../../helpers/authentication_helpers.rb"
require_relative "../../helpers/selenium_options.rb"

RSpec.describe "Create group", type: :feature, js: true do
  include AuthenticationHelpers

  it "creates a group" do
    log_in(ENV["CSSP_ADMIN_EMAIL"], ENV["CSSP_ADMIN_PASSWORD"])
    click_link "Group Management"

    click_button "Create Group"
    fill_in "Insert name here", with: "_test"
    fill_in "Your description here", with: "Group"
    click_button("", id: "submit-create-group-form")

    expect(page).to have_content "_test"
  end

  after do
    log_out
  end
end
