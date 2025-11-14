require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe "Associate Instance(s) with a user", type: :feature do
  it "Associates a user with an instance" do
    include_examples "Log In"
    click_link 'Instances'
    click_link 'Associate Instances'
    click_button 'Create New Instance Mapping'
    select('User', from: 'Type')
    select('csspoauth2@gmail.com', from: 'User')
    select('12345678')
    click_button 'Create Association'
    expect(page).to have_text('csspoauth2@gmail.com')
  end
end
