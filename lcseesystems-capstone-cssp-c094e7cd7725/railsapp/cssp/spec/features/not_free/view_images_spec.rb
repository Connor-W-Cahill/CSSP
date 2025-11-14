require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'View Images', type: :feature do
  it 'lists all AWS images ' do
    include_examples 'Log In'
    click_link 'Images'
    expect(page).to have_content('AMI ID')

  end
end