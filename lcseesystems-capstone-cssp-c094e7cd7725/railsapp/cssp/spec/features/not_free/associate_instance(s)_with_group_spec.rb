require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe "Associate Instance(s) with a group", type: :feature do
  it "Associates a group with an instance" do
    include_examples 'Log In'
    click_link 'Instances'
    click_link 'Associate Instances'
    click_button 'Create New Instance Mapping'
    select('Group', from: 'Type')
    select('CYBE467', from: 'Group')
    select('12345678')
    click_button 'Create Association'
    expect(page).to have_text('CYBE467')
  end
end
