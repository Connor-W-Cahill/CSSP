require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'View VPC', type: :feature do
  it 'Views a VPC' do
    include_examples "Login"
    click_link 'VPCs'
    click_button "CREATE VPC"
    fill_in 'Name', with: "Test VPC""
    fill_in 'CIDR Range", with: ‘/24
    click_button 'CREATE VPC'
    click_button 'ellipsis'
    click_button 'VIEW'
    expect(page).to have_text('Test VPC')
  end
end
