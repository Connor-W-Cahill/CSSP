require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Modify VPC', type: :feature do
  it 'Edits a VPC' do
    include_examples 'Login'
    click_link 'Manage VPCs'
    click_button 'Create VPC'
    fill_in 'VPC Name', with: 'Test VPC'
    fill_in 'CIDR Range', with: '/24'
    fill_in 'Description', with: 'Test VPC Description'
    click_button 'Create VPC'
    
    
    row = find('tr', text: 'Test VPC')
    button = row.find('button', text='View')
    button.click()
    click_button 'Edit'
    click_button 'Add IPv4'
    fill_in 'CIDR Range', with: '/25'
    click_button 'Add IPv4/IPv6 Address'

    expect(page).to have_text('/25')
  end
end
