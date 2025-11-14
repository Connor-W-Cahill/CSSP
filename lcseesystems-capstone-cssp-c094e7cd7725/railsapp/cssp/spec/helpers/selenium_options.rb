require 'selenium-webdriver'

def chrome_options
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--disable-gpu')
  options.add_argument('--headless')
  options.add_argument('--no-sandbox')
  
  Selenium::WebDriver::Chrome::Service.driver_path = '/usr/local/bin/chromedriver'
  
  options
end

Capybara.register_driver :selenium do |app|
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: chrome_options)
end

#Capybara.register_driver :selenium_chrome do |app|
#  Capybara::Selenium::Driver.new(app, browser: :chrome, options: chrome_options)
#end

#Capybara.default_driver = :chrome
#Capybara.javascript_driver = :selenium_chrome

