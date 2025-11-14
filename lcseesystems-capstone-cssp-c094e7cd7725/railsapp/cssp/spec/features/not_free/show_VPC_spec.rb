require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Show VPC', type: :feature do
  it 'shows specific details of a VPC' do
    include_examples 'Log In'
    click_link 'Manage VPCs'
    row = find('tr', text: 'Test')
    button = row.find('button', text: 'View')
    button.click()

    expect(page).to have_content('Subnet Listing')
  end
end