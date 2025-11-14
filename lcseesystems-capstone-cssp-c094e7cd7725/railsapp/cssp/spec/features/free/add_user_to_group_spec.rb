require 'capybara/rspec'
require_relative '../helpers/rs/authentication_helpers'

RSpec.describe "Add user to group", type: :feature, js:true do
  include AuthenticationHelpers

  before do
    log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
  end

  it "adds a user to a group" do
    click_on 'Manage Accounts'
    find('tr', text: ENV['CSSP_ADMIN_EMAIL']).click_link('', id: 'edit-account')
    select('_test', from: 'group')
    click_on 'Add User to Group'
    expect(page).to have_content('_test')
  end
end
