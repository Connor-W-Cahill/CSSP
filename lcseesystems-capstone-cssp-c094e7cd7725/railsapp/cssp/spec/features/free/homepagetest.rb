require 'rails_helper'
require 'rspec/rails'
#require 'selenium-webdriver'
require_relative '../../helpers/selenium_options.rb'

RSpec.feature 'Home Page' do
  scenario 'displays the text "Cyber Sandbox Software Portal"' do
#    Capybara.register_driver :selenium do |app|
#      Capybara::Selenium::Driver.new(app, browser: :chrome, options: chrome_options)
#    end

    visit '/'
    expect(page).to have_content('Cyber Sandbox Software Portal')
  end
end
