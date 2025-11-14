require 'capybara/rspec'

module InstanceHelpers
  def create_instance_for_user(email)
    click_on 'Images'
    click_on 'Create New Instance'
    select('User', from: 'choice')
    select(email, from: 'instanceAssociation')
    select('t2.micro', from: 'amiType')
    select('ami-09d4a06ab6d2ae051', from: 'selectedAMI')
    select('subnet-03aa0ae28a960e43d', from: 'subnetAssociation')
    click_on 'Create Instance'
    sleep(60)
    page.refresh
  end
end