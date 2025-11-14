# require 'capybara/rspec'
# require_relative 'log_in_spec.rb'
#
# RSpec.describe 'Edit secret', type: :feature, js:true do
#
#   include AuthenticationHelpers
#
#   before do
#     log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
#   end
#
#   it 'edits a secret' do
#     click_link 'Manage Secrets'
#
#     find('tr', text: 'Test Secret').find('a#edit-secret-information').click
#     fill_in 'Enter Secret Name...', with: 'New Test Secret'
#     fill_in 'Enter Secret Data...', with: 'New Test Data'
#
#     click_button 'Update Secret'
#     expect(page).to have_content('New Test Secret')
#
#   end
#
#   after do
#     log_out
#   end
# end