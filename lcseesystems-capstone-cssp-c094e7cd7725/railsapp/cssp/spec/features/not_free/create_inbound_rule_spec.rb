require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Create Subnet', type: :feature do
  it 'creates a new subnet' do
    include_examples 'Log In'


    click_link 'Manage VPCs'
    row = find('tr', text: 'Test')
    button = row.find('button', text: 'View')
    button.click()

    row1 = find('tr', text: 'Test')
    button1 = row1.find('button', text: 'Edit')
    button1.click()

    click_button 'Create Rule'

    select 'tcp', from: 'Protocol'
    fill_in '80', from: 'From port'
    fill_in '80', from: 'To port'

    click_button 'Create Rule'



  end
end