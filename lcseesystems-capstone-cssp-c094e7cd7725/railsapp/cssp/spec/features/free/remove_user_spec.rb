require 'capybara/rspec'
require_relative 'free/n_spec.rb'

RSpec.describe 'Remove User', type: :feature do
  it 'removes a single user email' do
    include_examples 'Log In'
    
    click_link 'Manage Accounts'
    click_on 'ADD USERS'
    fill_in 'User(s) email', with: 'krk0025@mix.wvu.edu'
    click_on 'ADD USERS'
    expect(page).to have_content 'krk0025@mix.wvu.edu'
    
     # Find the row containing the CYBE 467 group
     row = find('tr', text: 'krk0025@mix.wvu.edu')
     # Find the checkbox for that row and click it
     button = row.find('button', text='Delete')
     button.click()
     #Verification
     click_button 'Delete'
      
    expect(page).to_not have_content 'krk0025@mix.wvu.edu'
  end
end

#Requires seeding the database with user email “krk0025@mix.wvu.edu”
