require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Unassociate secret', type: :feature do
  it 'unassociates a secret association' do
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

    row = find('tr', text: '12345')
    button = row.find('button', text: 'Delete')
    button.click()

    #Another form accept - problem problem problem problem
    page.accept_confirm('Are you sure?')

    expect(page).to_not have_content('12345')

  end
end