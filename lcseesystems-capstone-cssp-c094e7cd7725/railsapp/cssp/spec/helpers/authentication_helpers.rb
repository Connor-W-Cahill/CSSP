require 'capybara/rspec'

module AuthenticationHelpers
  
  def log_in(email, password)
    visit '/'
    fill_in 'Email', with: email
    fill_in 'Password', with: password
    click_button 'Log in'
  end

  def log_out
    find(id: 'dropdownUser1').click
    find(id: 'account-dropdown').click
  end

  def sign_up(email, password)
    visit '/'
    click_on 'Sign up'
    fill_in 'Email', with: email
    fill_in 'Password', with: password
    fill_in 'Password confirmation', with: password
    click_button 'Sign up'
  end
end
