require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Stop Instance', type: :feature do
  it 'stops an individual instance' do
    include_examples 'Log In'
    click_link 'Instances'
    
    # Find the label containing the email address and the checkbox associated with it
    email_label = find('label', text: 'csspoauth2test@gmail.com')
    checkbox = email_label.find('input[type="checkbox"]')
    
    # Click the checkbox
    checkbox.click()
    
    # Assert that the checkbox is checked
    expect(checkbox).to be_checked

   # Stop the instance associated with the email provided
   Click_button “STOP INSTANCE”

  end
end
