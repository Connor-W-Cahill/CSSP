require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Create security group', type: :feature do
  it 'creates a new security group' do
    include_examples 'Log In'
    click_link 'Manage VPCs'
    row = find('tr', text: 'Test')
    button = row.find('button', text: 'View')
    button.click()

    click_button 'Create Security Group'

    fill_in 'Security Group Name', with: 'Test Sec Group'
    fill_in 'Description', with: 'Test'

    click_button 'Create Security Group'

  end
end