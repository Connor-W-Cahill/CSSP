require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Create User Instance from AMI', type: :feature do
  it 'creates a user instance from ami id' do
    include_examples 'Log In'
    click_link 'Images'
    click_button 'Create Instance from AMI'
    select 'krk0025@mix.wvu.edu', from: 'User'
    select '123456789', from:'AMI ID'
    select 'subnet-0123456789', from: 'Subnet'
    click_button 'Create Instance'

  end
end