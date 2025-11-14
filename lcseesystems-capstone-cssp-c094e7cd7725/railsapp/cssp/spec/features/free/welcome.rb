require 'capybara/rspec'

Capybara.register_driver(:chrome_headless) do |app|
  options = Selenium::WebDriver::Chrome::Options.new(
    args: %w[headless disable-gpu no-sandbox]
  )

  Capybara::Selenium::Driver.new(
    app,
    browser: :chrome,
    options: options
  )
end

RSpec.describe "Welcome", type: :feature, js:true do

  it 'views login screen' do
    visit 'http://localhost:3000'
  end

end
