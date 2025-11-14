require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe "Create AMI", type: :feature do
  it "creates an AMI from an existing instance" do
    include_examples 'Log In'
    click_link 'Instances'
    click_link 'Manage Instances'
    
    # Find the label containing the email address and the checkbox associated with it
    row = find('tr', text='Row 1')
    instance_ID = find('label', text: '123456789')
    manage = instance_ID.parent.find_next_sibling('td').find('button.manage')
    
   Click_button 'Create Image'

   # Confirm Success
   expect(page).to have_text('AMI Created')

  end
end
