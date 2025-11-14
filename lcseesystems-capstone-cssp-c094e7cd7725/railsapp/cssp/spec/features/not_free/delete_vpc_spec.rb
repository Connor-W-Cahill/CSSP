require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Delete VPC', type: :feature do
  it 'Deletes a VPC' do
    include_examples "Login"
    click_link 'Manage VPCs'
    click_button 'Create VPC'
    fill_in 'VPC Name', with: 'Test VPC'
    fill_in 'CIDR Range', with: '/24'
    fill_in 'Description', with: 'Test VPC Description'
    click_button 'Create VPC'
    
    button = row.find('button', text='Delete VPC')
    button.click()
    click_button 'Delete VPC'

    expect(page).not_to have_text('Test VPC')
  end
end
