require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Create User Instance from AMI', type: :feature do
  it 'creates a user instance from ami id' do
    include_examples 'Log In'
    click_link 'Images'
    click_button 'Create Instance from AMI'
    fill_in 'AMI ID', with: '123456789'
    fill_in 'Name', with: 'Instance 1'
    fill_in 'Public Key', with: 'Example Public Key'
    fill_in 'Instance Type', with: 't2.micro'
    fill_in 'Subnet', with: 'subnet-0123456789abcdef'
    click_button 'Create Instance'

  end
end