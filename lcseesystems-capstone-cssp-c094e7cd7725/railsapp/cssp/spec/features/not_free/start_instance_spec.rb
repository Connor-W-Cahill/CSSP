require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Start Instance', type: :feature do
  it 'starts an individual instance' do
    include_examples 'Log In'
    click_link 'Images'
    Click_button 'Create New Instance'
    select 'User', :from => 'Instance For'
    select 'csspoauth2test@gmail.com', :from => 'User'
    select 'Debian', :from => 'AMI'
    select '/24', :from => 'Subnet'
    click_button 'Create Instance'    
    
    click_link 'Instances'
    click_link 'Manage Instances'
    
    # Find the label containing the instance ID
    row = find('tr', text: '123456789')
    button = row.find('button', text: 'Start')
    button.click()

   expect(page).to have_content('123456789')

  end
end
