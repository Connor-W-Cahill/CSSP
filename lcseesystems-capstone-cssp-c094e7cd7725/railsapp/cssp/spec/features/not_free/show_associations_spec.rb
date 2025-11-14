require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Create secret association', type: :feature do
  it 'creates a secret association' do
    include_examples 'Log In'
    click_link 'Manage Secrets'
    click_button 'New Secret'
    fill_in 'Name', with: 'Test'
    fill_in 'Secret Data', with: 'Test Data'
    fill_in 'Description', with: 'Test Description'

    click_button 'Create Secret'

    expect(page).to have_content('Test')

    select 'User', from: 'Dropdown'
    select '12345', from: 'Secret ID'
    select 'csspoauth2test@gmail.com', from: 'User'
    fill_in 'Secret Instructions', with: 'Test Secret Instructions'
    expect(page).to have_content('12345')

    select 'Group', from: 'Dropdown'
    select '123456', from: 'Secret ID'
    select 'Test Group', from: 'Group'
    fill_in 'Secret Instructions', with: 'Test1 Secret Instructions'
    expect(page).to have_content('123456')

    click_button 'User Associations'
    expect(page).to have_content('12345')
    click_link 'Manage Secrets'

    click_button 'Group Associations'
    expect(page).to have_content('123456')

  end
end