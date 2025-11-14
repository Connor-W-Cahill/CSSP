./build-container
./start-container

From within the container run:

cd /railsapp/cssp
RAILS_ENV=test rails db:migrate
RAILS_ENV=test rails db:seed
rspec spec/features/free/log_in_spec.rb

