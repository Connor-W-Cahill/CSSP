require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Unassociate Instance(s) with User', type: :feature do
  it 'Unassociates a user with an instance' do
    include_examples "Log In"
    click_link "Instances"
    check 'All'
    click_button 'UNASSOCIATE'
    select('User', from: 'Type')
    select('csspoauth2@gmail.com', from: 'User')
    click_button 'UNASSOCIATE'
    expect(page).not_to have_text('csspoauth2@gmail.com')
  end
end
