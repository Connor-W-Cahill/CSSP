require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe "Auto-stop Instances", type: :feature do
  it "Sets a timer to stop all instances" do
    include_examples 'Log In'
    click_link 'Instances'
    click_button 'AUTO-STOP'
    fill_in 'Seconds', with: '1'
    click_button 'SET'
    sleep(30)
    expect(page).not_to have_text('Running')
  end
end
