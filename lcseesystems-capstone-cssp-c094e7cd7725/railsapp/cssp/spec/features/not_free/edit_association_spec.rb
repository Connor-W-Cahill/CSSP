require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Edit Association', type: :feature do
  it 'changes an instance ID of a current association' do
    include_examples 'Log In'
    click_link 'Associate Instances'
    row = find('tr', text: '123456789')
    button = row.find('button', text: 'Edit')
    button.click()

    expect(page).to have_selector('form#edit_association')
    select '5544332211', from: 'Instance ID'
    click_button 'Update Association'
    expect(page).to have_content('5544332211')
  end
end