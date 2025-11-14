#require 'capybara/rspec'
require 'rails_helper'
require 'rspec/rails'
require_relative '../../helpers/authentication_helpers.rb'
require_relative '../../helpers/selenium_options.rb'

RSpec.feature 'Home Page' do
  include AuthenticationHelpers
  scenario 'Logs in the admin user' do
    log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
    expect(page).to have_content(ENV['CSSP_ADMIN_EMAIL'])
  end
  after do
    log_out
  end
end
