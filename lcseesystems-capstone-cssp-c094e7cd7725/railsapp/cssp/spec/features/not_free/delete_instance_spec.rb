require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Delete Instance', type: :feature do
  it 'terminate an individual instance' do
    include_examples 'Log In'
    click_link 'Manage Instances'
    
     # Find the row containing the CYBE 467 group
     row = find('tr', text: '123456789')
     # Find the checkbox for that row and click it
     button = row.find('button', text='Terminate')
     button.click()
     #Verification

   # Start the instance associated with the email provided
   click_button 'Terminate'

  end
end
