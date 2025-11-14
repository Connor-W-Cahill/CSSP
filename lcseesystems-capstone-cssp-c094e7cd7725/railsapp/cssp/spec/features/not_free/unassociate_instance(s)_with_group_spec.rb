require 'capybara/rspec'
require_relative 'free/ee/log_in_spec.rb'

RSpec.describe 'Unassociate Instance(s) with Group', type: :feature do
  it 'Unassociates a group with an instance' do
    include_examples 'Log In'
    click_link 'Instances'
    check 'All'
    click_button 'UNASSOCIATE'
    select('Group', from: 'Type')
    select('CYBE 467', from: 'Group')
    click_button 'UNASSOCIATE'
    expect(page).not_to have_text('CYBE467')
  end
end
