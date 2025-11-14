require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'List Instances', type::feature do
  It 'lists instances associated with users' do
  Include_examples 'Login'
  click_link 'Istance Management'
  expect(page).to have_content 'instances-header'
 end
end
