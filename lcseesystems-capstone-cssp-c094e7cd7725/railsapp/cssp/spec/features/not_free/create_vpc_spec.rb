require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Create VPC', type: :feature, js:true do
  include AuthenticationHelpers

  before do
    log_in(ENV['CSSP_ADMIN_EMAIL'], ENV['CSSP_ADMIN_PASSWORD'])
  end
  it 'Creates a VPC' do

    click_link 'Manage VPCs'
    click_button 'Create VPC'

    fill_in 'Enter VPC Name...', with: 'Test VPC'
    fill_in 'Enter CIDR Range...', with: '192.168.2.0/24'
    fill_in 'Enter VPC Description...', with: 'Test VPC Description'

    click_button('', id: 'submit-create-vpc-form')
    expect(page).to have_text('Test VPC')
  end

  after do

    log_out
  end
end
