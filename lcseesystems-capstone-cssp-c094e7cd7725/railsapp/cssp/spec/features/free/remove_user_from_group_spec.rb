require 'capybara/rspec'
require_relative 'free/n_spec.rb'

RSpec.describe "Remove User from Group", type: :feature do
  it 'removes a single user from a group' do
    include_examples 'Log In'
    click_on 'Group Management'
    
    row = find('tr', text: 'CYBE 467')
    button = row.find('button', text: 'Show')
    button.click()
    
    fill_in 'Choose User', with: 'krk0025@mix.wvu.edu'
    click_on 'ADD USER TO GROUP'
    
    user = find('tr', text: 'krk0025@mix.wvu.edu')
    show = user.find('button', text: 'Remove from Group')
    show.click()
    
    expect(page).not_to have_content 'krk0025@mix.wvu.edu'
    
  end
end


#Requires seeding the database with user email “krk0025@mix.wvu.edu” who is part of the group named “CYBE 467”.
