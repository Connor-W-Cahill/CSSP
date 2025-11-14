require 'capybara/rspec'

RSpec.describe 'Create instance for user', type: :feature, js: true do
  include AuthenticationHelpers
  include InstanceHelpers

  before do
    log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
  end

  it 'creates an instance and associates it with a user' do
    create_instance_for_user(ENV['CSSP_ADMIN_EMAIL'])
    page.refresh
    expect(page).to have_content('running')
  end

  after do
    log_out
  end
end