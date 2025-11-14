require 'capybara/rspec'
require_relative 'free/n_spec.rb'

RSpec.describe 'Delete secret', type: :feature do
  it 'delete a secret' do
    include_examples 'Log In'
    click_link 'Manage Secrets'

    click_button 'New Secret'
    fill_in 'Name', with: 'Test'
    fill_in 'Secret Data', with: 'Test Data'
    fill_in 'Description', with: 'Test Description'

    click_button 'Create Secret'

    expect(page).to have_content('Test')

    row = find('tr', text: 'Test')
    button = row.find('button', text: 'Delete Secret')
    button.click()


    click_button 'Delete Secret'

    expect(page).to_not have_content('Test')

  end
end