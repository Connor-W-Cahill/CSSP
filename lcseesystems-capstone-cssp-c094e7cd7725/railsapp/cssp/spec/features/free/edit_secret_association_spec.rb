require 'capybara/rspec'
require_relative 'free/n_spec.rb'

RSpec.describe 'Edit secret association', type: :feature do
  it 'edits a secret association' do
    include_examples 'Log In'
    click_link 'Manage Secrets'
    click_button 'New Secret'
    fill_in 'Name', with: 'Test'
    fill_in 'Secret Data', with: 'Test Data'
    fill_in 'Description', with: 'Test Description'

    click_button 'Create Secret'

    expect(page).to have_content('Test')

    row = find('tr', text: 'Test')
    button = row.find('button', text: 'Edit Instructions')
    button.click()

    select 'User', from: 'Dropdown'
    select '54321', from: 'Secret ID'
    select 'krk0025@mix.wvu.edu', from: 'User'
    fill_in 'Secret Instructions', with: 'New Test Secret Instructions'
    expect(page).to have_content('54321')

  end
end