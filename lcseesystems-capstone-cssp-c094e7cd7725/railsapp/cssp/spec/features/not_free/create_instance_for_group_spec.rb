# require 'capybara/rspec'
# require_relative 'log_in_spec.rb'
#
# RSpec.describe 'Create instance for group', type: :feature, js: true do
#   include AuthenticationHelpers
#
#   before do
#     log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
#   end
#
#   it 'creates an instance and associates it with a group' do
#     click_on 'Images'
#     click_on 'Create New Instance'
#     select('Group', from: 'choice')
#     select('_test', from: 'gid')
#     select('ami-09d4a06ab6d2ae051', from: 'selectedAMI')
#     select('subnet-03aa0ae28a960e43d', from: 'subnetAssociation')
#     click_on 'Create Instance'
#     sleep(60)
#     page.refresh
#     expect(page).to have_content('running')
#   end
#
#   after do
#     log_out
#   end
# end