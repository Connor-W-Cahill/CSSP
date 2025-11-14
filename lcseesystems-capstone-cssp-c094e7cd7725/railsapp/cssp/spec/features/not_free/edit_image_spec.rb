require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Edit Image', type: :feature do
  it 'Edits the description of an existing image' do
    include_examples 'Log In'
    click_link 'Images'
    row = find('tr', text: '123456789')
    button = row.find('button', text: 'Edit Image')
    button.click()

    fill_in 'Description Box', with: 'New Test Description'

    click_button 'Update Image'

    expect(page).to have_content('New Test Description')
  end
end