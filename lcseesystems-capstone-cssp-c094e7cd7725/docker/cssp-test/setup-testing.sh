#!/bin/bash
cd /railsapp/cssp
RAILS_ENV=test bundle install
RAILS_ENV=test rails generate rspec:install
RAILS_ENV=test rails db:migrate
RAILS_ENV=test rails db:setup
