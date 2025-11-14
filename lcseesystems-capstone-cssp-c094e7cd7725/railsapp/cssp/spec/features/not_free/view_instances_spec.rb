# require 'capybara/rspec'
# require_relative '../helpers/instance_helpers'
#
# RSpec.describe 'View instances', type: :feature, js: true do
#   include AuthenticationHelpers
#   include InstanceHelpers
#
#   before do
#     log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
#     create_instance_for_user('_test@example.com')
#     log_out
#     sign_up('_test@example.com', '_test@example.com')
#   end
#
#   it 'allows a user to view instances associated with them' do
#     click_on 'My Instances'
#     sleep(5)
#     expect(page).to have_content('running')
#   end
#
#   after do
#     log_out
#   end
# end