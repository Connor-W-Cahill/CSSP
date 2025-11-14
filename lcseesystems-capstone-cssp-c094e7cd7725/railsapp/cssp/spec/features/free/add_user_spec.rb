require 'rails_helper'
require 'rspec/rails'
require_relative '../../helpers/authentication_helpers.rb'
require_relative '../../helpers/selenium_options.rb'

RSpec.describe "Add user", type: :feature, js:true do
  include AuthenticationHelpers

  it "adds a user to the database" do
    visit "/"
    log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
    click_link 'Manage Accounts'
    click_on 'Add User'
    fill_in 'new_email', with: 'user@example.com'
    click_on 'submit-add-user-form'
    expect(page).to have_content 'user@example.com'
  end
  
  after do
    log_out
  end
end
