require 'rails_helper'
require 'rspec/rails'
require_relative '../../helpers/authentication_helpers.rb'
require_relative '../../helpers/selenium_options.rb'


RSpec.describe "Sign up", type: :feature, js:true do
  include AuthenticationHelpers

  it 'allows a user to sign up' do
    sign_up('_test@example.com', '_test@example.com')
    expect(page).to have_current_path('/')
  end

  after do
    log_out
  end
end
