# require 'capybara/rspec'
# require_relative 'log_in_spec.rb'
#
#
#
#   RSpec.describe 'Create subnet', type: :feature, js:true do
#     include AuthenticationHelpers
#
#     before do
#       log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
#     end
#
#   it 'creates a new subnet' do
#
#     click_link 'Manage VPCs'
#     find('tr', text: 'Test VPC').click_link(id: 'view-vpc')
#     sleep(3)
#     click_button 'Create Subnet'
#     fill_in 'Enter Subnet Name...', with: 'Test Subnet'
#     fill_in 'Enter Subnet CIDR Range...', with: '192.168.2.0/24'
#     click_button('', id: 'submit-create-subnet-form')
#
#
#     expect(page).to have_content('Test Subnet')
#
#
#   end
# end