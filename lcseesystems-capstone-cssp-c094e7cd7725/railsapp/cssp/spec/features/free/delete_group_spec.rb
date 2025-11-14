require "rails_helper"
require "rspec/rails"
require_relative "../../helpers/authentication_helpers.rb"
require_relative "../../helpers/selenium_options.rb"

RSpec.describe "Delete group", type: :feature, js: true do
  include AuthenticationHelpers

  it "deletes a group" do
    log_in(ENV["CSSP_ADMIN_EMAIL"], ENV["CSSP_ADMIN_PASSWORD"])

    click_link "Group Management"

    #Create the group
    click_button "Create Group"
    fill_in "Insert name here", with: "Test1"
    fill_in "Your description here", with: "Group"
    click_button("", id: "submit-create-group-form")
    expect(page).to have_content "Test1"

    #Find and Delete the group
    row = find("tr", text: "Test1")
    row.click_link("", id: "delete-group")
    sleep 1
    page.accept_confirm("Are you sure?")
    expect(page).to_not have_content "Test1"
  end

  after do
    log_out
  end
end
