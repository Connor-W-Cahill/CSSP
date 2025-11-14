require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Create Subnet', type: :feature do
  it 'creates a new subnet' do
    include_examples 'Log In'
    click_link 'Manage VPCs'
    row = find('tr', text: 'Test')
    button = row.find('button', text: 'View')
    button.click()

    click_button 'Delete'

    expect(page).to_not have_content('Test Subnet')


  end
end