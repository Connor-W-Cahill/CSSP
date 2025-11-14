#!/bin/bash

bundle exec whenever --update-crontab --set environment=development

(echo "${AWS_ACCESS_KEY_ID}" && echo "${AWS_SECRET_ACCESS_KEY}" && echo "${REGION}" && echo) | aws configure

sudo service cron restart
sudo service cron status

if [ ! -f "db/development.sqlite3" ]; then
    rails db:migrate
    rails db:seed
fi

bundle exec puma

tail -f log/development.log